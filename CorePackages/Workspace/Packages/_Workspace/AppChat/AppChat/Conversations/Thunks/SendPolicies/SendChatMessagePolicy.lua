local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Immutable = require(parent.AppCommonLib).Immutable

local SendMessagePolicy = require(script.Parent.SendMessagePolicy)
local MessageModel = require(AppChat.Models.MessageModel)
local DateTime = require(parent.Time).DateTime

local ReceivedChatResponse = require(AppChat.Conversations.Thunks.ReceivedChatResponse)
local SendingMessage = require(AppChat.Conversations.Actions.SendingMessage)
local SentMessage = require(AppChat.Conversations.Actions.SentMessage)
local StatusCodes = require(parent.Http).StatusCodes
local MessageFailedToSend = require(AppChat.Conversations.Actions.MessageFailedToSend)
local MessageModerated = require(AppChat.Conversations.Actions.MessageModerated)
local responseStatus = require(parent.AppChatNetworking).Constants.ResponseStatus
local NavigateIntoChat = require(AppChat.Actions.NavigateIntoChat)
local ReceivedChannelsMigrationConflict = require(AppChat.Conversations.Actions.ReceivedChannelsMigrationConflict)
local EnumScreens = require(AppChat.EnumScreens)
local getDeepValue2 = require(AppChat.Utils.getDeepValue2)
local ConversationChannels = require(AppChat.Models.ConversationChannels)
local GetConversationMessageListStore = require(AppChat.Stores.GetConversationMessageListStore)
local FFlagAppChatCoalesceSendMessageWrites = require(AppChat.Flags.FFlagAppChatCoalesceSendMessageWrites)
local FFlagAppChatPerfTracking = require(AppChat.Flags.FFlagAppChatPerfTracking)
local FFlagAppChatMessageTTIMilestones = require(AppChat.Flags.FFlagAppChatMessageTTIMilestones)
local AppChatPerfTracker = require(AppChat.Telemetry.AppChatPerfTracker)

local count = 0

local result = require(AppChat.Logger):new(script.Name)

local function getAscendingNumber() -- 1 equivalent call inferred from this helper
	count += 1
	return count
end

local SendChatMessagePolicy = setmetatable({}, SendMessagePolicy)
SendChatMessagePolicy.__index = SendChatMessagePolicy

function SendChatMessagePolicy:new(conversationId, replyingToMessage)
	return setmetatable({
		messageSendingId = MessageModel.newSendingId(),
		conversationId = conversationId,
		replyingToMessage = replyingToMessage,
	}, self)
end

function SendChatMessagePolicy:onBeforeSendingMessage(object)
	result:trace(
		"onBeforeSendingMessage conversationId: {} messageSendingId: {}, replyingToId: {}",
		self.conversationId,
		self.messageSendingId,
		if self.replyingToMessage then self.replyingToMessage.id else nil
	)

	local deepValue2 = getDeepValue2(object:getState(), `ChatAppReducer.Conversations.{self.conversationId}`)
	local moderationType = deepValue2 and deepValue2.moderationType

	local sending = MessageModel.newSending(Immutable.JoinDictionaries({
		id = self.messageSendingId,
		order = getAscendingNumber(), -- inferred equivalent call
		conversationId = self.conversationId,
		repliesTo = self.replyingToMessage,
		sent = DateTime.now(),
		moderationType = moderationType,
	}, self:sendingMessagePayload()))
	self.sendingMessageStableKey = sending.stableKey
	assert(sending, "Failed to create sending message placeholder")

	object:dispatch(SendingMessage(self.conversationId, sending))
end

function SendChatMessagePolicy:sendingMessagePayload()
	error("Override me")
end

function SendChatMessagePolicy:onSuccess(object, p)
	result:debug(
		"Message sent successfully. conversationId: {} messageSendingId: {} replyingToId: {}",
		self.conversationId,
		self.messageSendingId,
		if self.replyingToMessage then self.replyingToMessage.id else nil
	)

	if FFlagAppChatPerfTracking then
		if FFlagAppChatMessageTTIMilestones then
			local v = { conversationId = self.conversationId }
			AppChatPerfTracker.trackMilestone(
				AppChatPerfTracker.Events.MessageSendTTI,
				AppChatPerfTracker.Milestone.PrimaryDataReady.Name,
				v
			)
			AppChatPerfTracker.trackSubphase(
				AppChatPerfTracker.Events.MessageSendTTI,
				AppChatPerfTracker.Milestone.PrimaryDataReady.Name,
				AppChatPerfTracker.Milestone.PrimaryDataReady.Subphase.ResponseReceived,
				v
			)
		else
			AppChatPerfTracker.start(AppChatPerfTracker.Events.MessageSendResponseToFinalRender, {
				conversationId = self.conversationId,
			})
		end
	end

	if FFlagAppChatCoalesceSendMessageWrites then
		GetConversationMessageListStore(false).batchMutations(function()
			object:dispatch(SentMessage(self.conversationId, self.messageSendingId))
			object:dispatch(
				ReceivedChatResponse(self.conversationId, p.responseBody, self.sendingMessageStableKey)
			)
		end)
		return p
	end

	object:dispatch(SentMessage(self.conversationId, self.messageSendingId))
	object:dispatch(ReceivedChatResponse(self.conversationId, p.responseBody, self.sendingMessageStableKey))
	return p
end

function SendChatMessagePolicy:onFailure(object, data)
	result:error(
		"Failed to send message. conversationId: {}, messageSendingId: {}, responseCode: {}",
		self.conversationId,
		self.messageSendingId,
		data.responseCode
	)

	if FFlagAppChatPerfTracking then
		if FFlagAppChatMessageTTIMilestones then
			local v = { conversationId = self.conversationId }
			AppChatPerfTracker.trackMilestone(
				AppChatPerfTracker.Events.MessageSendTTI,
				AppChatPerfTracker.Milestone.PrimaryDataReady.Name,
				v
			)
			AppChatPerfTracker.trackSubphase(
				AppChatPerfTracker.Events.MessageSendTTI,
				AppChatPerfTracker.Milestone.PrimaryDataReady.Name,
				AppChatPerfTracker.Milestone.PrimaryDataReady.Subphase.ResponseReceived,
				v
			)
		else
			AppChatPerfTracker.start(AppChatPerfTracker.Events.MessageSendResponseToFinalRender, {
				conversationId = self.conversationId,
			})
		end
	end

	local flag = not data
		or data.responseCode ~= nil and data.responseCode ~= StatusCodes.OK
		or data.StatusCode ~= nil and data.StatusCode ~= StatusCodes.OK
		or not data.responseBody
		or not data.responseBody.messages
		or #data.responseBody.messages == 0

	if flag then
		local statusCode = data.StatusCode
		if statusCode == StatusCodes.CONFLICT then
			result:error("Message sent conflicting system (409). Reloading messages...")
			object:dispatch(ReceivedChannelsMigrationConflict())
			object:dispatch(NavigateIntoChat({
				screen = EnumScreens.ChatLanding,
				params = { key = tostring(os.clock()) },
			}))
		else
			object:dispatch(MessageFailedToSend(self.conversationId, self.messageSendingId))
			result:error("Message could not be sent, no response body or no messages in response body")
		end
	elseif
		data.responseBody.messages[1].status
		and data.responseBody.messages[1].status == responseStatus.MODERATED
	then
		object:dispatch(MessageModerated(self.conversationId, self.messageSendingId))
		result:error("Message was moderated.")
	else
		object:dispatch(MessageFailedToSend(self.conversationId, self.messageSendingId))
		result:error("Message could not be sent, no response body or no messages in response body")
	end

	return data
end

return SendChatMessagePolicy