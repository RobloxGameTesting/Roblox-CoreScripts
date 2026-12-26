local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TelemetryService = game:GetService("TelemetryService")

local GameDetail = script:FindFirstAncestor("GameDetail")
local parent = GameDetail.Parent
local AppPage = require(parent.RobloxAppEnums).AppPage
local DataStatus = require(parent.DataHydration).DataStatus
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local getSduiApiStore = SduiSharedUtilities.getSduiApiStore
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local buildExperienceDetailsPageRequest = require(script.Parent.buildExperienceDetailsPageRequest)
local getExperienceDetailsPageKey = require(script.Parent.getExperienceDetailsPageKey)
local FFlagLuaAppEdpPrefetch = require(parent.SharedFlags).FFlagLuaAppEdpPrefetch

local defineFastInt = game:DefineFastInt("LuaAppEdpPrefetchIdleWaitSeconds", 15)

local v = {
	eventName = "EdpPrefetchOutlivedFetchTimeout",
	description = "A prefetched EDP response finished waiting for idle after the SDUI store's fetch timeout",
	lastUpdated = { 26, 12, 2 },
	backends = { "EventIngest" },
	throttlingPercentage = 10000,
}

local dict = {}

local function takePrefetchStatus(key: string)
	if dict[key] == nil then
		return "miss"
	end
	dict[key] = nil

	local sduiApiStore = getSduiApiStore()
	if sduiApiStore.isInFlight(key) then
		return "pending"
	end
	local data, v = sduiApiStore.getData(key)
	if data.status(false) == DataStatus.Failed then
		return "failed"
	end
	return v and "miss" or "hit"
end

local function readAccount() -- 2 equivalent calls inferred from this helper
	local localPlayer = Players.LocalPlayer
	local getAccountGeneration = getSduiApiStore().getAccountGeneration
	return
		if localPlayer ~= nil then localPlayer.UserId else nil,
		if getAccountGeneration ~= nil then getAccountGeneration(false) else nil
end

local function prefetchExperienceDetailsPage(p: string, callback)
	if not FFlagLuaAppEdpPrefetch then
		return nil
	end
	local sduiApiStore = getSduiApiStore()
	local experienceDetailsPageKey = getExperienceDetailsPageKey(p)
	if sduiApiStore.isInFlight(experienceDetailsPageKey) then
		return nil
	end
	local _, v2 = sduiApiStore.getData(experienceDetailsPageKey)
	if not v2 then
		return nil
	end

	local v3 = {}
	local function waitsForHome(): boolean -- 2 equivalent calls inferred from this helper
		return dict[experienceDetailsPageKey] == v3
	end

	local loadTimer = SduiSharedUtilities.SduiLoadTimer.createLoadTimer(AppPage.ExperienceDetail)
	local experienceDetailsPageRequest = buildExperienceDetailsPageRequest(p, loadTimer)
	experienceDetailsPageRequest.url = UrlBuilder.addQueryString(experienceDetailsPageRequest.url, {
		prefetch = "true",
	})

	local apiProto = experienceDetailsPageRequest.apiProto
	local startTime = os.clock()
	local account, v4 = readAccount() -- inferred equivalent call

	local function assertSameAccount() -- 2 equivalent calls inferred from this helper
		local account2, v = readAccount() -- inferred equivalent call
		if account2 ~= account or v ~= v4 then
			error("EDP prefetch: the account changed while the response waited for idle")
		end
	end
	experienceDetailsPageRequest.apiProto = {
		decode = function(buf: buffer)
			local startTime2 = os.clock()
			local sum = startTime2 + defineFastInt
			while callback ~= nil and waitsForHome() and not callback() and os.clock() < sum do -- inferred equivalent call
				RunService.Heartbeat:Wait()
			end

			local now = os.clock()
			if now - startTime > SduiSharedUtilities.SduiRetryPolicy.getFetchTimeoutSec() then
				TelemetryService:LogEvent(v, {
					customFields = {
						requestSeconds = startTime2 - startTime,
						idleWaitSeconds = now - startTime2,
						reachedIdleWaitLimit = tostring(sum <= now),
					},
					standardizedFields = { Enum.TelemetryStandardizedField.AddOsInfo },
				})
			end
			assertSameAccount() -- inferred equivalent call

			local decoded = apiProto.decode(buf)
			if waitsForHome() then -- inferred equivalent call
				RunService.Heartbeat:Wait()
				assertSameAccount() -- inferred equivalent call
			end
			return decoded
		end,
		jsonDecode = apiProto.jsonDecode,
	}

	local ifNeeded = sduiApiStore.fetchIfNeeded(experienceDetailsPageRequest)
	if sduiApiStore.isInFlight(experienceDetailsPageKey) then
		dict[experienceDetailsPageKey] = v3
	end
	return ifNeeded
end

return {
	prefetchExperienceDetailsPage = prefetchExperienceDetailsPage,
	takePrefetchStatus = takePrefetchStatus,
}