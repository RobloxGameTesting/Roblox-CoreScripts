local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local ConversationChannels = require(AppChat.Models.ConversationChannels)
local serializeChatTimeoutRange = require(script.Parent.serializeChatTimeoutRange)

local FFlagAppChatEnforceTimeoutsOnUnfilteredChat = require(AppChat.Flags.FFlagAppChatEnforceTimeoutsOnUnfilteredChat)
local FFlagAppChatReactiveFeatureRestrictions = require(parent.SharedFlags).FFlagAppChatReactiveFeatureRestrictions

local function getEffectiveChatTimeoutDetails(p, p2, p3, p4: number?)
	local v = p4 or DateTime.now().UnixTimestamp
	local endTimestamp = if p and p.endTimestamp then p.endTimestamp else 0
	local endTimestamp2 = if p2 and p2.endTimestamp then p2.endTimestamp else 0

	local requiresAcknowledgement = FFlagAppChatReactiveFeatureRestrictions
		and p ~= nil
		and p.requiresAcknowledgement == true
	local requiresAcknowledgement2 = FFlagAppChatReactiveFeatureRestrictions
		and p2 ~= nil
		and p2.requiresAcknowledgement == true
	local v2 = requiresAcknowledgement or requiresAcknowledgement2
	local v3 = if endTimestamp < endTimestamp2 then p2 else p

	local timeoutEndTimestamp = math.max(endTimestamp, endTimestamp2)

	local v4 = timeoutEndTimestamp > v or v2

	local isTimedOut
	if FFlagAppChatEnforceTimeoutsOnUnfilteredChat then
		isTimedOut = v4
	else
		isTimedOut = v4 and p3 ~= ConversationChannels.ModerationType.TrustedComms
	end

	return {
		isTimedOut = isTimedOut,
		timeoutEndTimestamp = timeoutEndTimestamp,
		decisionEventId = if v3 then v3.decisionEventId else nil,
		duration = if v3 then v3.duration else nil,
		requiresAcknowledgement = if FFlagAppChatReactiveFeatureRestrictions then v2 else nil,
	}
end

return getEffectiveChatTimeoutDetails