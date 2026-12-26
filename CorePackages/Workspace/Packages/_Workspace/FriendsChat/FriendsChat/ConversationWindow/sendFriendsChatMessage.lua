local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local SignalsExperimental = require(parent.SignalsExperimental)
local ExpChatShared = require(parent.ExpChatShared)
local ChatUIPrimitives = require(parent.ChatUIPrimitives)
local ExpChatPerfTracker = ChatUIPrimitives.Telemetry.ExpChatPerfTracker

local AppChatNetworking = require(parent.AppChatNetworking)
local createConversationFromFriendPlaceholder = require(parent.AppChat.createConversationFromFriendPlaceholder)
local GetConversationMessageStore = require(parent.AppChat.GetConversationMessageStore)
local GetConversationMessageListStore = require(parent.AppChat.GetConversationMessageListStore)
local ingestNewerMessages = require(parent.AppChat.ingestNewerMessages)
local ChatConversationTelemetryEvents = require(parent.AppChat.ChatConversationTelemetryEvents)
local SendMessageError = require(parent.AppChat.SendMessageError)

local ExpChatConversationListAdapter = require(script.Parent.Parent.ConversationList.ExpChatConversationListAdapter)

local getConversationMessageSentInfo = require(script.Parent.Parent.Telemetry.ChatConversation.getConversationMessageSentInfo)
local FFlagFriendsChatMessageSendPerfTracking = require(FriendsChat.Flags.FFlagFriendsChatMessageSendPerfTracking)
local FriendsChatTabName = require(FriendsChat.FriendsChatTabName)

local serializeParticipantIdsForTelemetry = require(script.Parent.Parent.Telemetry.App.serializeParticipantIdsForTelemetry)

local result = ExpChatShared.Logger:new(script.Name)

local function isSendResponseAccepted(data): boolean
	if data == nil or data.responseBody == nil then
		return false
	end
	if data.responseCode ~= nil and data.responseCode ~= 200 then
		return false
	end
	if data.StatusCode ~= nil and data.StatusCode ~= 200 then
		return false
	end

	local messages = data.responseBody.messages
	if messages == nil or #messages == 0 then
		return false
	end

	local status = messages[1].status
	return status == nil or status == "" or status == "success"
end

local function sendFriendsChatMessage(data)
	local text = data.text
	local conversationId = data.conversationId
	local isFriendPlaceholder = data.isFriendPlaceholder
	local hasRealConversation = data.hasRealConversation
	local emit = data.emit

	local text2 = "sending-friends-message-" .. HttpService:GenerateGUID(false)

	local result2 = false
	if FFlagFriendsChatMessageSendPerfTracking then
		result2 = ExpChatPerfTracker.start(
			ExpChatPerfTracker.Events.MessageSendToWindowRenderInterval,
			{ messageId = text2 },
			{ tabName = FriendsChatTabName }
		)
	end

	task.spawn(function()
		local conversationId2 = conversationId or ""
		local localPlayer = Players.LocalPlayer
		if isFriendPlaceholder and conversationId ~= nil then
			if result2 then
				ExpChatPerfTracker.cancel(ExpChatPerfTracker.Events.MessageSendToWindowRenderInterval, {
					messageId = text2,
				})
			end
			local conversationStore = ExpChatConversationListAdapter.getConversationStore()
			local conversation = conversationStore.getConversation(conversationId, false)
			if conversation == nil then
				result:warning(`Unable to find friend placeholder {conversationId}`)
				return
			end

			local conversationFromFriendPlaceholder = createConversationFromFriendPlaceholder(
				conversation,
				if localPlayer then localPlayer.UserId else 0
			)
			if conversationFromFriendPlaceholder == nil then
				result:warning(`Unable to create conversation for friend placeholder {conversationId}`)
				return
			end

			local success, result3 = conversationFromFriendPlaceholder:await()
			if not success or result3 == nil then
				result:warning(`Failed to create conversation for friend placeholder {conversationId}`)
				return
			end

			conversationId2 = result3.id
			if data.onFriendPlaceholderConversationCreated ~= nil then
				data.onFriendPlaceholderConversationCreated(conversationId2)
			end
		elseif not hasRealConversation then
			if result2 then
				ExpChatPerfTracker.cancel(ExpChatPerfTracker.Events.MessageSendToWindowRenderInterval, {
					messageId = text2,
				})
			end
			return
		end

		local conversationMessageStore = GetConversationMessageStore(false)
		local conversationMessageListStore = GetConversationMessageListStore(false)

		local v = {
			id = text2,
			type = "user",
			content = text,
			created_at = tostring(os.time()),
			sender_user_id = if localPlayer then localPlayer.UserId else nil,
			status = "Pending",
			conversationId = conversationId2,
		}

		conversationMessageStore.upsertMessages({ [text2] = v })
		conversationMessageListStore.prependMessages(conversationId2, { text2 })

		local content = string.rep("#", utf8.len(text) or #text)

		local conversation = ExpChatConversationListAdapter.getConversationStore().getConversation(
			conversationId2,
			false
		)
		local recipientIds = serializeParticipantIdsForTelemetry(
			if conversation then conversation.participants else nil,
			if localPlayer then localPlayer.UserId else 0
		)

		AppChatNetworking.http.SendChatTextMessage(nil, conversationId2, text)
			:andThen(function(data)
				emit(
					ChatConversationTelemetryEvents.ConversationMessageSent,
					getConversationMessageSentInfo(data, recipientIds)
				)

				if not isSendResponseAccepted(data) then
					conversationMessageStore.updateMessage(text2, { content = content, status = "Failed" })
					return
				end

				local responseBody = data.responseBody
				local messages = responseBody.messages or {}

				SignalsExperimental.batch(function()
					local result = ingestNewerMessages(conversationId2, messages)
					if #result == 0 then
						conversationMessageStore.updateMessage(text2, { content = content, status = "Failed" })
						return
					end
					ExpChatConversationListAdapter.updateConversationPreviewFromMessages(conversationId2, messages, {
						hasUnreadMessages = false,
						localUserId = if localPlayer then localPlayer.UserId else 0,
					})

					conversationMessageListStore.removeMessage(conversationId2, text2)
					conversationMessageStore.removeMessage(text2)
				end)
			end)
			:catch(function(err)
				result:warning(`Failed to send message to {conversationId2}: {tostring(err)}`)

				emit(ChatConversationTelemetryEvents.ConversationMessageSent, {
					messageSentResult = SendMessageError.OtherFailure,
					recipientIds = recipientIds,
				})

				conversationMessageStore.updateMessage(text2, { content = content, status = "Failed" })
			end)
	end)
end

return sendFriendsChatMessage