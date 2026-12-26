local Players = game:GetService("Players")

local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local DateTime = require(parent.Time).DateTime
local GenerateStringId = require(parent.AppCommonLib).GenerateStringId
local SharedFlags = require(parent.SharedFlags)
local Logger = require(script.Parent.Logger)

local GetFFlagEnableSocialCards = SharedFlags.GetFFlagEnableSocialCards

local FFlagAppChatEnableAutotranslation = require(AppChat.Flags.FFlagAppChatEnableAutotranslation)

local MessageModel = {
	SenderTypes = {
		User = "user",
		System = "system",
		UnknownType = "unknown_type",
	},
	MessageTypes = {
		PlainText = "PlainText",
		Link = "Link",
		System = "System",
	},
	LinkTypes = { Game = "Game" },
	ModerationTypes = {
		TrustedComms = "trusted_comms",
		Moderated = "moderated",
		Invalid = "invalid",
		UnknownType = "unknown_type",
	},
	VisibilityTypes = {
		Visible = "visible",
		Hidden = "hidden",
		Invalid = "invalid",
	},
}

function MessageModel.new(options)
	MessageModel.__index = MessageModel

	local options2 = options or {}

	setmetatable(options2, MessageModel)

	return options2
end

function MessageModel.newSendingId()
	return "sending-message-" .. GenerateStringId()
end

function MessageModel:newSending()
	assert(self, "props argument is missing")
	assert(self.id, "props.id argument is missing")
	assert(self.messageType, "props.messageType argument is missing")
	assert(self.order, "props.order argument is missing")
	assert(self.conversationId, "props.conversationId argument is missing")
	assert(self.sent, "props.sent argument is missing")

	local messageModel = MessageModel.new(self)

	messageModel.senderTargetId = tostring(Players.LocalPlayer.UserId)
	messageModel.senderType = MessageModel.SenderTypes.User
	messageModel.moderated = false
	messageModel.failed = false

	messageModel.stableKey = messageModel.id

	return messageModel
end

function MessageModel.fromChannelsApi(replies_to, conversationId, previousMessageId, _)
	if not MessageModel.DoRequiredFieldsPresentFromChannelsApi(replies_to) then
		return nil
	end

	local messageModel = MessageModel.new()

	messageModel.id = replies_to.id
	messageModel.read = true
	messageModel.sent = DateTime.fromIsoDate(replies_to.created_at)
	messageModel.conversationId = tostring(conversationId)
	messageModel.previousMessageId = previousMessageId
	messageModel.filteredForReceivers = false
	messageModel.content = replies_to.content
	messageModel.previewContent = replies_to.preview_content
	if replies_to.type == MessageModel.SenderTypes.User then
		messageModel:serializeForUserMessage(replies_to)
	elseif replies_to.type == MessageModel.SenderTypes.System then
		messageModel:serializeForSystemMessage(replies_to)
	end
	messageModel.cards = if GetFFlagEnableSocialCards() then replies_to.cards else nil
	if GetFFlagEnableSocialCards() then
		messageModel.senderTargetId = tostring(replies_to.sender_user_id)
	end

	messageModel.stableKey = messageModel.id

	messageModel.isBadgeable = replies_to.is_badgeable
	messageModel.isPreviewable = replies_to.is_previewable

	if FFlagAppChatEnableAutotranslation then
		messageModel.contentToDisplay = replies_to.content_to_display
	end

	return messageModel
end

function MessageModel:serializeForUserMessage(data)
	self.senderTargetId = tostring(data.sender_user_id)
	self.senderType = MessageModel.SenderTypes.User
	self.moderationType = data.moderation_type
	self.repliesTo = MessageModel.fromChannelsApi(data.replies_to, nil, nil, true)

	if
		data.visibility
		and (
			data.visibility == MessageModel.VisibilityTypes.Visible
			or data.visibility == MessageModel.VisibilityTypes.Hidden
		)
	then
		self.visibility = data.visibility
	else
		self.visibility = MessageModel.VisibilityTypes.Invalid
		Logger:debug("Message visibility type is invalid for message id: " .. self.id)
	end
	self.messageType = MessageModel.MessageTypes.PlainText
end

function MessageModel:serializeForSystemMessage(_)
	self.senderType = MessageModel.SenderTypes.System
	self.messageType = MessageModel.MessageTypes.System
end

function MessageModel:DoRequiredFieldsPresentFromChannelsApi()
	if not self then
		return false
	end

	if self.type == MessageModel.SenderTypes.User then
		return self.id and self.sender_user_id and self.created_at
	elseif self.type == MessageModel.SenderTypes.System then
		return self.id and self.created_at
	end
	return false
end

function MessageModel:parseContentFromChannelsApi(p)
	self.messageType = MessageModel.MessageTypes.PlainText
	self.content = p.content
end

function MessageModel:fromSentChannelsApi(conversationId, stableKey)
	if not MessageModel.DoRequiredFieldsPresentForSentFromChannelsApi(self) then
		return nil
	end

	local messageModel = MessageModel.new()
	messageModel.id = self.messages[1].id
	messageModel.senderTargetId = tostring(self.messages[1].sender_user_id)
	messageModel.senderType = MessageModel.SenderTypes.User
	messageModel.read = true
	messageModel.sent = DateTime.fromIsoDate(self.messages[1].created_at)
	messageModel.conversationId = tostring(conversationId)
	messageModel.previousMessageId = ""
	messageModel.moderationType = self.messages[1].moderation_type

	messageModel.stableKey = stableKey or messageModel.id
	messageModel.isBadgeable = self.messages[1].is_badgeable
	messageModel.isPreviewable = self.messages[1].is_previewable

	messageModel.filteredForReceivers = false

	messageModel.messageType = MessageModel.MessageTypes.PlainText
	messageModel.content = self.messages[1].content
	messageModel.repliesTo = MessageModel.fromChannelsApi(self.messages[1].replies_to, nil, nil, true)

	if
		self.visibility
		and (
			self.visibility == MessageModel.VisibilityTypes.Visible
			or self.visibility == MessageModel.VisibilityTypes.Hidden
		)
	then
		messageModel.visibility = self.visibility
	else
		messageModel.visibility = MessageModel.VisibilityTypes.Visible
		Logger:debug("Message visibility type is invalid for message id: " .. messageModel.id)
	end

	return messageModel
end

function MessageModel.DoRequiredFieldsPresentForSentFromChannelsApi(p)
	return p and p.messages and #p.messages > 0 and p.messages[1].id and p.messages[1].created_at
end

return MessageModel