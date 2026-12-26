local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local DataHydration = require(parent.DataHydration)
local LuauPolyfill = require(parent.LuauPolyfill)
local React = require(parent.React)
local Signals = require(parent.Signals)
local createCurrentTimeSignal = require(parent.SignalsUtils).createCurrentTimeSignal
local clearTimeout = LuauPolyfill.clearTimeout
local setTimeout = LuauPolyfill.setTimeout

local ConversationChannels = require(AppChat.Models.ConversationChannels)
local GetChatModerationStatusDataHydration = require(AppChat.Stores.GetChatModerationStatusDataHydration)
local getEffectiveChatTimeoutDetails = require(AppChat.Utils.getEffectiveChatTimeoutDetails)
local toTimeoutEntry = require(AppChat.Utils.toTimeoutEntry)

local FFlagAppChatReactiveFeatureRestrictions = require(parent.SharedFlags).FFlagAppChatReactiveFeatureRestrictions

local result = require(AppChat.Logger):new(script.Name)

local function areChatTimeoutDetailsEqual(a, b): boolean
	return a.isTimedOut == b.isTimedOut
		and a.timeoutEndTimestamp == b.timeoutEndTimestamp
		and a.decisionEventId == b.decisionEventId
		and a.duration == b.duration
		and (not FFlagAppChatReactiveFeatureRestrictions or a.requiresAcknowledgement == b.requiresAcknowledgement)
end

local function useChatTimeoutDetailsFromHydration(p)
	local fn = React.useMemo(function()
		if FFlagAppChatReactiveFeatureRestrictions then
			return function()
				return DateTime.now().UnixTimestamp
			end
		end
		return createCurrentTimeSignal(1)
	end, {})

	local chatModerationStatusDataHydration = GetChatModerationStatusDataHydration(false)
	local userStatus
	local v = false
	if FFlagAppChatReactiveFeatureRestrictions then
		userStatus, v = chatModerationStatusDataHydration.getCachedUserStatus()
	else
		userStatus = chatModerationStatusDataHydration.getUserStatus()
	end

	local conversationId = p.conversationId
	local currentUserStatus = userStatus
	local v2 = false
	if conversationId then
		if FFlagAppChatReactiveFeatureRestrictions then
			currentUserStatus, v2 = chatModerationStatusDataHydration.getCachedConversationStatus(conversationId)
		else
			currentUserStatus = chatModerationStatusDataHydration.getConversationStatus(conversationId)
		end
	end

	React.useEffect(function()
		if FFlagAppChatReactiveFeatureRestrictions and (v or v2) then
			chatModerationStatusDataHydration.refreshStatuses(if conversationId then { conversationId } else nil):catch(function()
				result:warning("Failed to fetch Party Chat moderation status")
			end)
		end
	end, { conversationId, v2, chatModerationStatusDataHydration, v })

	local computed = React.useMemo(
		function()
			return Signals.createComputed(function(p2)
				local data = userStatus.data(p2)
				local status = userStatus.status(p2)
				local data2 = currentUserStatus.data(p2)
				local status2 = currentUserStatus.status(p2)

				return getEffectiveChatTimeoutDetails(
					if status ~= DataHydration.DataStatus.Failed then toTimeoutEntry(data) else nil,
					if conversationId and status2 ~= DataHydration.DataStatus.Failed then toTimeoutEntry(data2) else nil,
					p.conversationModerationType,
					fn(p2)
				)
			end, areChatTimeoutDetailsEqual)
		end,
		{
			conversationId,
			currentUserStatus.data,
			currentUserStatus.status,
			fn,
			p.conversationModerationType,
			userStatus.data,
			userStatus.status,
		}
	)

	if FFlagAppChatReactiveFeatureRestrictions then
		React.useEffect(function()
			local result2

			local effect = Signals.createEffect(function(p)
				local v = result2
				if v then
					clearTimeout(v)
					result2 = nil
				end

				local result3 = computed(p)
				local unixTimestamp = DateTime.now().UnixTimestamp

				if result3.isTimedOut and unixTimestamp < result3.timeoutEndTimestamp then
					result2 = setTimeout(function()
						result2 = nil
						chatModerationStatusDataHydration.refreshStatuses(if conversationId then { conversationId } else nil):catch(function()
							result:warning("Failed to refresh expired Party Chat restriction")
						end)
					end, (result3.timeoutEndTimestamp - unixTimestamp + 1) * 1000)
				end
			end)

			return function()
				local v = result2
				if v then
					clearTimeout(v)
				end
				effect()
			end
		end, { conversationId, computed, chatModerationStatusDataHydration })
	end

	return computed
end

return useChatTimeoutDetailsFromHydration