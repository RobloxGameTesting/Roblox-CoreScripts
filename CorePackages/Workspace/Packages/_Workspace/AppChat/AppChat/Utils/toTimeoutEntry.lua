local AppChat = script:FindFirstAncestor("AppChat")

local GetChatModerationStatusDataHydration = require(AppChat.Stores.GetChatModerationStatusDataHydration)
local serializeChatTimeoutRange = require(AppChat.Utils.serializeChatTimeoutRange)

local function toTimeoutEntry(data)
	if data == nil or data.status ~= "active" then
		return nil
	end
	return {
		endTimestamp = data.endTimestamp,
		decisionEventId = data.decisionEventId,
		duration = data.duration,
		requiresAcknowledgement = data.requiresAcknowledgement,
	}
end

return toTimeoutEntry