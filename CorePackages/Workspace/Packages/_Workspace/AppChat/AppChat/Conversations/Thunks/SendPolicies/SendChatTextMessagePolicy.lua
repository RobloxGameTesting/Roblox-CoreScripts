local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local result = require(AppChat.Logger):new(script.Name)

local MessageModel = require(AppChat.Models.MessageModel)
local SendChatMessagePolicy = require(script.Parent.SendChatMessagePolicy)

local SendChatTextMessagePolicy = setmetatable({}, SendChatMessagePolicy)
SendChatTextMessagePolicy.__index = SendChatTextMessagePolicy

function SendChatTextMessagePolicy:new(name, messageText, p, decorators)
	result:info(
		"New policy constructed for conversationId: {} messageText: {}, replyingToId: {}",
		name,
		messageText,
		if p then p.id else nil
	)

	local result2 = SendChatMessagePolicy:new(name, p)
	setmetatable(result2, self)

	result2.messageText = messageText
	result2.decorators = decorators

	return result2
end

function SendChatTextMessagePolicy.sendMessage(data, _)
	result:info(
		"sendMessage - conversationId: {} messageText: {}, replyingToId: {}",
		data.conversationId,
		data.messageText,
		if data.replyingToMessage then data.replyingToMessage.id else nil
	)

	return AppChatNetworking.http.SendChatTextMessage(
		nil,
		data.conversationId,
		data.messageText,
		if data.replyingToMessage then data.replyingToMessage.id else nil
	)
end

function SendChatTextMessagePolicy.sendingMessagePayload(p)
	return {
		messageType = MessageModel.MessageTypes.PlainText,
		content = p.messageText,
	}
end

return SendChatTextMessagePolicy