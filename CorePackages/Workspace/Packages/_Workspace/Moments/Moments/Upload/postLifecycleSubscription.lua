local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local NotificationService = game:GetService("NotificationService")

local MomentsCommon = require(parent.MomentsCommon)
local RealtimeDelivery = require(parent.RealtimeDelivery)
local SharedFlags = require(parent.SharedFlags)
local Signals = require(parent.Signals)
local MomentsGetMomentsUserStore = require(parent.DataHydration.MomentsGetMomentsUserStore)
local getLocalUserId = require(Moments.Utils.getLocalUserId)

local defineFastFlag = game:DefineFastFlag("MomentsPostReviewTelemetry", false)

local result = require(parent.Loggers).Logger:new("Moments.Upload")

local signal, fn = Signals.createSignal({})

local function getWakeVersion(p, key: number)
	return signal(p)[key] or 0
end

local function advanceWakeVersion(localUserId: number) -- 2 equivalent calls inferred from this helper
	local clone = table.clone(signal(false))
	clone[localUserId] = (clone[localUserId] or 0) + 1
	fn(clone)
end

local set = {}

local function recordPostOutcome(key: string)
	set[key] = true
end

local function hasPostOutcome(key: string): boolean
	return set[key] == true
end

local set2 = {}

local result2
local onUnhideConnection

local function onPostLifecycleEvent(data)
	if SharedFlags.FFlagMomentsPostFeedback and type(data) == "table" then
		result:debug(
			"event=post_lifecycle_event type={} status={} isNewPost={} postAssetId={}",
			tostring(data.type),
			tostring(data.status),
			tostring(data.isNewPost),
			tostring(data.postAssetId)
		)
	end

	if
		type(data) ~= "table"
		or data.type ~= "PostStatusChanged"
		or data.status ~= "Published" and data.status ~= "Rejected"
		or type(data.postAssetId) ~= "string"
		or data.postAssetId == ""
	then
		return
	end
	local localUserId = getLocalUserId()
	if localUserId == nil then
		return
	end
	if defineFastFlag and data.isNewPost == true then
		local text = data.postAssetId .. ":" .. data.status
		if not set2[text] then
			set2[text] = true
			MomentsCommon.Analytics.reportMomentsCreationStep(
				"post_review",
				data.status == "Published" and "success" or "failed"
			)
		end
	end
	if SharedFlags.FFlagMomentsOptimisticProfilePending then
		advanceWakeVersion(localUserId) -- inferred equivalent call
	end
	if SharedFlags.FFlagMomentsRefreshProfileOnPostStatus then
		local momentsGetMomentsUserStore = MomentsGetMomentsUserStore(false)
		momentsGetMomentsUserStore.invalidateUser(localUserId)
	end
end

local function onAppResumed()
	local localUserId = getLocalUserId()
	if localUserId ~= nil then
		advanceWakeVersion(localUserId) -- inferred equivalent call
	end
end

local function subscribe(p, p2)
	if result2 ~= nil then
		return
	end
	local v = p or RealtimeDelivery.RobloxEventReceiver.new(NotificationService)
	result2 = v:observeEvent("MomentsPostLifecycleV1", onPostLifecycleEvent)
	if SharedFlags.FFlagMomentsOptimisticProfilePending then
		local v2 = p2
		if v2 == nil then
			local success, result = pcall(function()
				return game:GetService("AppLifecycleObserverService")
			end)
			if success then
				v2 = result
			end
		end
		if v2 ~= nil then
			onUnhideConnection = v2.OnUnhide:Connect(onAppResumed)
		end
	end
end

local function unsubscribe()
	if result2 ~= nil then
		result2:disconnect()
		result2 = nil
	end
	if onUnhideConnection ~= nil then
		onUnhideConnection:Disconnect()
		onUnhideConnection = nil
	end
end

return {
	subscribe = subscribe,
	unsubscribe = unsubscribe,
	getWakeVersion = getWakeVersion,
	wake = advanceWakeVersion,
	recordPostOutcome = recordPostOutcome,
	hasPostOutcome = hasPostOutcome,
}