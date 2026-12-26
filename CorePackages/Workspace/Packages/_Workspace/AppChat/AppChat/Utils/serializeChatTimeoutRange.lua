local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)

local FFlagAppChatReactiveFeatureRestrictions = require(parent.SharedFlags).FFlagAppChatReactiveFeatureRestrictions

local function serializeChatTimeoutRange(data, seconds: number?)
	local now = DateTime.now()
	local unixTimestamp = (DateTime.fromIsoDate(data.start_time) or now).UnixTimestamp
	local unixTimestamp2 = (DateTime.fromIsoDate(data.end_time) or now).UnixTimestamp

	return {
		endTimestamp = math.clamp(
			(seconds or now.UnixTimestamp) + data.time_remaining,
			-17987443200,
			253402300799
		),

		decisionEventId = data.decision_event_id,
		duration = math.clamp(unixTimestamp2 - unixTimestamp, 0, 253402300799),
		requiresAcknowledgement =
			if FFlagAppChatReactiveFeatureRestrictions then data.requires_acknowledgement == true else nil,
	}
end

return serializeChatTimeoutRange