local Players = game:GetService("Players")

local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local AppChatNetworking = require(parent.AppChatNetworking)
local Cryo = require(parent.Cryo)

local OrderedMap = require(parent.AppCommonLib).OrderedMap
local Constants = require(AppChat.Constants)
local Conversation = require(script.Parent.Conversation)
local DateTime = require(parent.Time).DateTime

local function getMessageId(p)
	return p.id
end

local function messageSortPredicate(a, b): boolean
	local sent = a and a.sent
	local sent2 = b and b.sent
	if not sent and not sent2 then
		return (a and a.id or "") > (b and b.id or "")
	elseif not sent then
		return false
	elseif not sent2 then
		return true
	end
	local unixTimestamp = a.sent:GetUnixTimestamp()
	local sentUnixTimestamp = b.sent:GetUnixTimestamp()

	if unixTimestamp == sentUnixTimestamp then
		return a.id > b.id
	end
	return unixTimestamp < sentUnixTimestamp
end

local function sendingMessageSortPredicate(a, b): boolean
	return a.order < b.order
end

local function convertToLegacyConversationType(kind: string, source: string) -- 1 equivalent call inferred from this helper
	if source == "friends" then
		return Conversation.Type.ONE_TO_ONE_CONVERSATION
	elseif kind == "group" then
		return Conversation.Type.MULTI_USER_CONVERSATION
	elseif kind == "one_to_one" then
		return Conversation.Type.ONE_TO_ONE_CONVERSATION
	end

	return Conversation.Type.ONE_TO_ONE_CONVERSATION
end

local function getFriendId(p): string
	local localPlayer = Players.LocalPlayer
	if localPlayer then
		for _, participant_user_id in p.participant_user_ids do
			if tostring(participant_user_id) ~= tostring(localPlayer.UserId) then
				return "friends:" .. tostring(participant_user_id)
			end
		end
	end

	return "friends:unknown-id"
end

local function getConversationId(p) -- 2 equivalent calls inferred from this helper
	return if p.source == "friends" then getFriendId(p) else tostring(p.id)
end

local ConversationChannels = {}

ConversationChannels.ModerationType = {
	TrustedComms = "trusted_comms",
	Moderated = "moderated",
	Invalid = "invalid",
	UnknownType = "unknown_type",
}
ConversationChannels.UserPendingStatus = {
	Invalid = "invalid",
	Pending = "pending",
	NotPending = "not_pending",
}
ConversationChannels.OsaAcknowledgementStatus = AppChatNetworking.Constants.OsaAcknowledgementStatusResponse
ConversationChannels.UserOptedIntoChatMessagesStatus = AppChatNetworking.Constants.UserOptedIntoChatMessagesStatusResponse
ConversationChannels.CallButtonEligibility = {
	Eligible = "eligible",
	Ineligible = "ineligible",
}
ConversationChannels.Source = {
	Friends = "friends",
	Channels = "channels",
	Chat = "chat",
}
ConversationChannels.Type = {
	Group = "group",
	OneToOne = "one_to_one",
}

function ConversationChannels.getEmptyMessages()
	return OrderedMap.new(getMessageId, messageSortPredicate)
end
function ConversationChannels.getEmptySendingMessages()
	return OrderedMap.new(getMessageId, sendingMessageSortPredicate)
end

function ConversationChannels.mockBase()
	return {
		source = "channels",
		type = "one_to_one",
		createdAt = nil,

		messages = ConversationChannels.getEmptyMessages(),
		sendingMessages = ConversationChannels.getEmptySendingMessages(),
		id = "1-2-3",
		clientId = "1-2-3",
		initiator = "1",
		hasUnreadMessages = false,
		conversationType = Conversation.Type.ONE_TO_ONE_CONVERSATION,
		hasGroupUp = false,
		usersTyping = {},
		isUserLeaving = false,
		fetchingOlderMessages = false,
		serverState = Constants.ServerState.CREATED,
		pinnedGame = {},
		moderationType = ConversationChannels.ModerationType.TrustedComms,
		userPendingStatus = ConversationChannels.UserPendingStatus.NotPending,
		participantPendingStatus = ConversationChannels.UserPendingStatus.NotPending,
		callButtonEligibility = nil,
		previewMessageId = nil,
		previewContent = nil,

		lastUpdated = DateTime.now(),
		title = "test",
		titleForViewer = "test",
		isDefaultTitle = false,

		participants = { "1" },

		osaAcknowledgementStatus = ConversationChannels.OsaAcknowledgementStatus.NotApplicable,
		userOptedIntoChatMessages = ConversationChannels.UserOptedIntoChatMessagesStatus.NotApplicable,
		previousCursor = nil,
		nextCursor = nil,
		fetchedOldestMessage = nil,
	}
end

function ConversationChannels.mock(options)
	return Cryo.Dictionary.join(ConversationChannels.mockBase(), options or {})
end

function ConversationChannels.response(data)
	return {
		source = if data.source then data.source else "channels",
		type = if data.type then data.type else "one_to_one",
		created_at = if data.created_at then data.created_at else "2021-01-01T00:00:00Z",
		created_by = if data.created_by then data.created_by else 1,
		id = if data.id then data.id else "1-2-3",
		name = if data.name then data.name else "test",
		participant_user_ids = if data.participant_user_ids then data.participant_user_ids else { 1 },
		unread_message_count = if data.unread_message_count then data.unread_message_count else 0,
		updated_at = if data.updated_at then data.updated_at else "2021-01-01T00:00:00Z",
		messages = if data.messages then data.messages else {},
		moderation_type = if data.moderation_type then data.moderation_type else "trusted_comms",
		user_pending_status = if data.user_pending_status then data.user_pending_status else "not_pending",
		participant_pending_status =
			if data.participant_pending_status then data.participant_pending_status else "not_pending",

		success = if data.success then data.success else nil,
		preview_message = if data.preview_message then data.preview_message else nil,
		hasGroupUp = if data.hasGroupUp then data.hasGroupUp else false,
		osa_acknowledgement_status = if data.osa_acknowledgement_status then data.osa_acknowledgement_status else nil,

		user_opted_into_chat_messages =
			if data.user_opted_into_chat_messages then data.user_opted_into_chat_messages else nil,

		call_button_eligibility = data.call_button_eligibility,
	}
end

function ConversationChannels.fromChannelsApi(data)
	local v = ({})

	v.source = data.source
	v.type = data.type
	v.createdAt = data.created_at

	v.messages = ConversationChannels.getEmptyMessages()
	v.sendingMessages = ConversationChannels.getEmptySendingMessages()
	v.id = getConversationId(data) -- inferred equivalent call

	v.clientId = ""
	v.initiator = tostring(data.created_by)
	v.hasUnreadMessages = data.unread_message_count > 0
	v.conversationType = convertToLegacyConversationType(data.type, data.source) -- inferred equivalent call
	v.usersTyping = {}
	v.isUserLeaving = false
	v.fetchingOlderMessages = false
	if data.source == "friends" then
		v.serverState = Constants.ServerState.NONE
	else
		v.serverState = Constants.ServerState.CREATED
	end
	v.pinnedGame = {}
	v.moderationType = data.moderation_type
	v.userPendingStatus = data.user_pending_status
	v.participantPendingStatus = data.participant_pending_status
	v.callButtonEligibility = data.call_button_eligibility
	local preview_message = data.preview_message
	if preview_message then
		if preview_message.is_previewable then
			v.previewMessageId = preview_message.id
		end
		v.previewContent = preview_message.content or preview_message.preview_content
	end
	v.hasGroupUp = if data.has_group_up then data.has_group_up else false
	v.lastUpdated = DateTime.fromIsoDate(data.updated_at)

	v.title = data.name
	v.titleForViewer = ""
	v.isDefaultTitle = data.name == nil

	v.participants = {}
	if data.participant_user_ids then
		for _, participant_user_id in data.participant_user_ids do
			table.insert(v.participants, tostring(participant_user_id))
		end
	end

	if data.osa_acknowledgement_status then
		v.osaAcknowledgementStatus = data.osa_acknowledgement_status
	end

	if data.user_opted_into_chat_messages then
		v.userOptedIntoChatMessages = data.user_opted_into_chat_messages
	end

	return v
end

function ConversationChannels.getFriendConversationId(participant_user_ids)
	return getFriendId({ participant_user_ids = participant_user_ids })
end

function ConversationChannels.getConversationId(p)
	return getConversationId(p) -- inferred equivalent call
end

return ConversationChannels