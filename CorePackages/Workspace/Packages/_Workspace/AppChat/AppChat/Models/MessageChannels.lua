local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local AppChatNetworking = require(parent.AppChatNetworking)

local MessageModel = require(script.Parent.MessageModel)
local DateTime = require(parent.Time).DateTime

local MessageChannels = {}

function MessageChannels.responseUser(data)
	return {
		id = if data.id then data.id else "message-id",
		type = MessageModel.SenderTypes.User,
		sender_user_id = if data.sender_user_id then data.sender_user_id else 1,
		sent = if data.sent then data.sent else DateTime.fromIsoDate("2021-01-01T00:00:00Z"),
		content = if data.content then data.content else "message-content",
		created_at = if data.created_at then data.created_at else DateTime.fromIsoDate("2021-01-01T00:00:00Z"),
		moderation_type = if data.moderation_type then data.moderation_type else "trusted_comms",

		is_previewable = data.is_previewable ~= nil and data.is_previewable,
		is_badgeable = data.is_badgeable ~= nil and data.is_badgeable,
	}
end

function MessageChannels.responseSystem(data)
	return {
		id = if data.id then data.id else "message-id",
		type = "system",
		sent = if data.sent then data.sent else "2021-01-01T00:00:00Z",
		content = if data.content then data.content else "message-content",
		created_at = if data.created_at then data.created_at else "2021-01-01T00:00:00Z",
	}
end

return MessageChannels