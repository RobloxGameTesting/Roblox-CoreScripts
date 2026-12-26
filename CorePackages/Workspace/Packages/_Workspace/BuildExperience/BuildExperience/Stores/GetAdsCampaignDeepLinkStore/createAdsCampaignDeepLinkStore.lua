local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Signals = require(parent.Signals)
local createSessionScopedSignal = require(parent.SignalsUtils).createSessionScopedSignal
local AdCampaignEligibility = require(parent.DataHydration.AdCampaignEligibility)
local canCreateCampaign = require(BuildExperience.Components.Ads.adCampaignEligibilityUtils).canCreateCampaign
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local FFlagBuildAdsNotificationRouting = require(parent.SharedFlags).FFlagBuildAdsNotificationRouting

local function createAdsCampaignDeepLinkStore()
	local sessionScopedSignalSet = {}

	local sessionScopedSignal, fn = createSessionScopedSignal(nil)

	local sessionScopedSignal2, fn2 = createSessionScopedSignal("idle")
	local sessionScopedSignal3, fn3 = createSessionScopedSignal(function()
		return {}
	end)

	local sessionScopedSignal4, fn4 = createSessionScopedSignal(nil)

	local function claim(id: string): boolean -- 1 equivalent call inferred from this helper
		local result = sessionScopedSignal(false)
		if result == nil or result.id ~= id or sessionScopedSignal4(false) == id then
			return false
		end
		fn4(id)
		return true
	end

	local function finish(id: string) -- 1 equivalent call inferred from this helper
		local result = sessionScopedSignal(false)
		if result ~= nil and result.id == id then
			local result2 = sessionScopedSignal2(false)
			if result2 == "pending" or result2 == "refreshing" then
				fn2("cancelled")
			end
			fn(nil)
		end
	end

	local function createChat()
		local sessionScopedSignal5, fn = createSessionScopedSignal(nil)
		local signal, fn5 = Signals.createSignal(0)

		local sessionScopedSignal6, fn6 = createSessionScopedSignal(nil)

		local sessionScopedSignal7, fn7 = createSessionScopedSignal(nil)

		local function updateScope(
			universeId: number?,
			sessionId: string?,
			isPageVisible: boolean,
			canPresent: boolean?
		)
			local result = sessionScopedSignal5(false)
			local v = {
				universeId = universeId,
				sessionId = sessionId,
				isPageVisible = isPageVisible,
				canPresent = canPresent,
			}
			if result ~= nil then
				local flag = result.universeId ~= universeId or result.sessionId ~= sessionId
				if not flag and result.isPageVisible == isPageVisible and result.canPresent == canPresent then
					return
				end
				if flag then
					local flag2 = result.universeId == universeId
						and (result.sessionId == nil or result.sessionId == "")
						and sessionId ~= nil
						and sessionId ~= ""
						and sessionScopedSignal6(false) ~= nil
					if flag2 then
						local result2 = sessionScopedSignal7(false)
						if
							result2 ~= nil
							and result2.universeId == universeId
							and result2.sessionId == result.sessionId
						then
							fn7(v)
						end
					else
						fn6(nil)
						fn5(function(x)
							return x + 1
						end)
					end
				end
			end
			fn(v)
		end

		local function connect(p, callback, callback2)
			if FFlagBuildAdsNotificationRouting then
				sessionScopedSignalSet[sessionScopedSignal5] = true
			end
			local v
			local currentData
			local currentStatus
			local v2 = false
			local thread
			local thread2

			local function complete(outcome: string): boolean
				local v3 = v
				if v3 == nil then
					return false
				end
				v = nil
				if thread2 ~= nil then
					task.cancel(thread2)
					thread2 = nil
				end
				if thread ~= nil then
					task.cancel(thread)
					thread = nil
				end
				local result = sessionScopedSignal(false)
				if result == nil or result.id ~= v3.id then
					outcome = "cancelled"
				elseif outcome == "eligible" and os.clock() >= v3.expiresAt then
					outcome = "timeout"
				end
				if result ~= nil and result.id == v3.id then
					fn2(outcome)
					finish(v3.id) -- inferred equivalent call
				end
				callback("AD_CAMPAIGN_DEEP_LINK_ELIGIBILITY", { universeId = v3.universeId }, {
					requestId = v3.id,
					outcome = outcome,
				})
				return outcome == "eligible"
			end

			local effect = Signals.createEffect(function(p2)
				local result = sessionScopedSignal(p2)
				local result2 = sessionScopedSignal5(p2)
				local v3 = result2 ~= nil
					and result2.isPageVisible
					and result ~= nil
					and result2.universeId == result.universeId
				if v ~= nil and (not v3 or result == nil or result.id ~= v.id) then
					complete("cancelled")
				end
				if not v3 or result == nil then
					return
				end

				local eligibility = p.getEligibility(result.universeId)
				local data = eligibility.data(p2)
				local status = eligibility.status(p2)
				if v == nil then
					if not claim(result.id) then -- inferred equivalent call
						return
					end
					v = result
					currentData = data
					currentStatus = status
					v2 = status == "NotReady"
					local timeLeft = result.expiresAt - os.clock()
					if timeLeft <= 0 then
						complete("timeout")
						return
					end
					fn2("refreshing")
					thread = task.delay(timeLeft, function()
						thread = nil
						complete("timeout")
					end)
					if FFlagBuildAdsNotificationRouting then
						thread2 = task.defer(function()
							thread2 = nil
							if v == nil or v.id ~= result.id then
								return
							end
							local eligibility = p.fetchEligibility(result.universeId)
							v2 = v2 or eligibility.status(false) == "NotReady"
						end)
					else
						local eligibility2 = p.fetchEligibility(result.universeId)
						v2 = v2 or eligibility2.status(false) == "NotReady"
					end
					return
				end

				if status == "NotReady" then
					v2 = true
				elseif status == "Ready" then
					if currentStatus == "Ready" and data == currentData then
						return
					end

					if
						FFlagBuildAdsNotificationRouting
						and result2 ~= nil
						and result2.canPresent == false
						and canCreateCampaign(data)
					then
						return
					end
					if complete(canCreateCampaign(data) and "eligible" or "ineligible") and callback2(data) then
						fn6(result.id)
						callback(
							"AD_CAMPAIGN_DEEP_LINK_PRESENTED",
							{ universeId = result.universeId },
							{ requestId = result.id }
						)
					end
				elseif status == "Failed" and (currentStatus ~= "Failed" or v2) then
					complete("failed")
				end
			end)

			return function()
				sessionScopedSignalSet[sessionScopedSignal5] = nil
				effect()
				complete("cancelled")
			end
		end

		return {
			getScopeRevision = signal,
			updateScope = updateScope,
			connect = connect,
			clearPresentedRequest = function()
				fn6(nil)
			end,
			getPresentedRequestId = function()
				return sessionScopedSignal6(false)
			end,
			startCreate = function()
				fn7(sessionScopedSignal5(false))
			end,
			finishCreate = function(): boolean
				local result = sessionScopedSignal7(false)
				local result2 = sessionScopedSignal5(false)
				fn7(nil)
				return result ~= nil
					and result2 ~= nil
					and result.universeId == result2.universeId
					and result.sessionId == result2.sessionId
			end,
		}
	end

	return {
		getRequest = sessionScopedSignal,
		getStatus = sessionScopedSignal2,
		hasVisibleChat = function(universeId): boolean
			for k in sessionScopedSignalSet do
				local result = k(false)
				if result ~= nil and result.isPageVisible and result.universeId == universeId then
					return true
				end
			end
			return false
		end,
		begin = function(id, universeId): boolean
			local result = sessionScopedSignal3(false)
			if result[id] then
				return false
			end
			local clone = table.clone(result)
			clone[id] = true
			fn3(clone)
			fn2(universeId ~= nil and "pending" or "idle")

			fn(
				if universeId ~= nil then { id = id, universeId = universeId, expiresAt = os.clock() + 10 } else nil
			)
			return true
		end,
		claim = claim,
		finish = finish,
		createChat = createChat,
		reset = function()
			fn(nil)
			fn2("idle")
			fn3({})
			fn4(nil)
		end,
	}
end

return createAdsCampaignDeepLinkStore