local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)

local ChatMessage = require(AppChat.Components.ChatConversation.ChatMessage)
local CustomMessageEntryContainer = require(AppChat.Components.ChatConversation.CustomMessageEntryContainer)
local EnumMessageTypes = require(AppChat.Components.ChatConversation.EnumMessageTypes)
local MessageListContext = require(script.Parent.MessageListContext)
local MessageModel = require(AppChat.Models.MessageModel)
local SystemMessage = require(AppChat.Components.ChatConversation.SystemMessage)
local SystemMessageContainer = require(AppChat.Components.ChatConversation.SystemMessageContainer)

local GetFFlagEnableSocialCards = require(parent.SharedFlags).GetFFlagEnableSocialCards

local function isValidMessageAndSenderType(messageType: string?, senderType: string?): boolean -- 1 equivalent call inferred from this helper
	if senderType == MessageModel.SenderTypes.System then
		return messageType == EnumMessageTypes.System
	elseif senderType == MessageModel.SenderTypes.User then
		return messageType == EnumMessageTypes.PlainText or messageType == EnumMessageTypes.Link
	elseif messageType == EnumMessageTypes.Custom then
		return true
	end
	return false
end

local function MessageRow(props)
	local messageList = React.useContext(MessageListContext)
	assert(messageList ~= nil, "MessageRow must be rendered inside a MessageListContext provider")
	local item = props.item

	if not isValidMessageAndSenderType(item.messageType, item.senderType) then -- inferred equivalent call
		return React.createElement(SystemMessage, { Text = messageList.invalidMessageTypeText })
	end

	local debugElement
	if messageList.isDebugEnabled then
		debugElement = React.createElement("StringValue", { Value = tostring(item.messageId) })
	end

	if item.messageType == EnumMessageTypes.Custom then
		return React.createElement(CustomMessageEntryContainer, {
			openViewProfile = messageList.openViewProfile,
			customEntryType = item.customEntryType,
			conversationId = messageList.conversationId,
		})
	elseif item.messageType == EnumMessageTypes.System then
		return React.createElement(SystemMessageContainer, {
			cards = if GetFFlagEnableSocialCards() then item.cards else nil,
			text = item.content,
			parentWidth = messageList.width,
			sent = item.sent,
			showDateTime = item.showDateTime,
			messageId = item.messageId,
			senderTargetId = if GetFFlagEnableSocialCards() then item.senderTargetId else nil,
			conversationId = messageList.conversationId,

			debugElement = debugElement,
		})
	end

	local joined = Cryo.Dictionary.join(item.additionalProps or {}, {
		onDetailsOpened = if item.additionalProps ~= nil then messageList.onDetailsOpened else nil,
		openGameDetailsPage = messageList.openGameDetailsPage,
		openMomentsDeepLink = messageList.openMomentsDeepLink,
		shareLink = item.shareLink,
	})

	return React.createElement(ChatMessage, {
		additionalProps = joined,
		content = item.content,
		debugElement = debugElement,
		failed = item.failed,
		filteredForReceivers = item.filteredForReceivers,
		isIncoming = item.isIncoming,
		isNewSender = item.isNewSender,
		isSending = item.isSending,
		isUnfiltered = item.moderationType == MessageModel.ModerationTypes.TrustedComms,
		isLastMessageInMessageGroup = item.isLastMessageInMessageGroup,
		isLastIncomingChatMessage = item.messageId == messageList.lastIncomingChatMessageId,
		messageDefaultNoticeText = messageList.messageDefaultNoticeText,
		conversationId = messageList.conversationId,
		messageId = item.messageId,
		messageModeratedNoticeText = messageList.messageModeratedNoticeText,
		messageHiddenNoticeText = messageList.messageHiddenNoticeText,
		messageType = item.messageType,
		moderated = item.moderated,
		openViewProfile = messageList.openViewProfile,
		parentWidth = messageList.width,
		readingMessagesIsEnabled = true,
		senderUserId = item.senderTargetId,
		sent = item.sent,
		showDateTime = item.showDateTime,
		showDisplayName = item.showDisplayName,
		shouldShowName = item.sender.shouldShowName,
		thumbnail = item.sender.thumbnail,
		wideMode = messageList.wideMode,
		unknownUserText = messageList.unknownUserText,
		viewProfileOnAvatarPressed = messageList.viewProfileOnAvatarPressed,
		closeKeyboard = messageList.closeKeyboard,
		inputBoxRef = messageList.inputBoxRef,
		repliesTo = item.repliesTo,
		visibility = item.visibility,
	})
end

return MessageRow