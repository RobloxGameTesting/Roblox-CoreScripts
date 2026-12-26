local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local Cryo = require(parent.Cryo)
local SignalsExperimental = require(parent.SignalsExperimental)

local ConversationChannels = require(AppChat.Models.ConversationChannels)
local GetConversationStore = require(AppChat.Stores.GetConversationStore)
local getResponseBody = require(script.Parent.getResponseBody)
local buildValidMessages = require(script.Parent.buildValidMessages)
local ingestBatch = require(script.Parent.ingestBatch)
local IngestOperation = require(script.Parent.IngestOperation)
local FFlagAppChatIngestConversationMessages = require(AppChat.Flags.FFlagAppChatIngestConversationMessages)
local searchIntroducedConversationIds = require(AppChat.Stores.searchIntroducedConversationIds)
local FFlagAppChatAnyServerSideConversationSearch = require(AppChat.Flags.FFlagAppChatAnyServerSideConversationSearch)

local function isInitialCursor(kind: string?): boolean -- 2 equivalent calls inferred from this helper
	return kind == nil or kind == ""
end

local function upsertConversationResponse(p, conversation)
	if conversation == nil or conversation.status == "failed" then
		return
	end

	if
		conversation.source == ConversationChannels.Source.Channels
		and conversation.type == ConversationChannels.Type.OneToOne
		and conversation.participant_user_ids ~= nil
	then
		p.removeConversation(
			ConversationChannels.getFriendConversationId(conversation.participant_user_ids)
		)
	end

	local conversationChannels = ConversationChannels.fromChannelsApi(conversation)

	if FFlagAppChatAnyServerSideConversationSearch then
		SignalsExperimental.batch(function()
			p.upsertConversation(conversationChannels)

			searchIntroducedConversationIds.remove(conversationChannels.id)
		end)
	else
		p.upsertConversation(conversationChannels)
	end

	if FFlagAppChatIngestConversationMessages then
		local validMessages = buildValidMessages(conversationChannels.id, conversation.messages or {})
		if #validMessages > 0 then
			ingestBatch(conversationChannels.id, validMessages, IngestOperation.Prepend)
		end
	end
end

local function upsertConversationResponses(p, responseBody) -- 1 equivalent call inferred from this helper
	if responseBody == nil or responseBody.conversations == nil then
		return
	end

	for _, conversation in responseBody.conversations do
		upsertConversationResponse(p, conversation)
	end
end

local function beginFetch(p, p2: string?)
	p.setListStatus({
		isFetchingConversations = true,
		isFetchingNextPage = not isInitialCursor(p2), -- inferred equivalent call

		error = Cryo.None,
	})
end

local function ingestSuccess(p, cursor: string?, p2)
	local responseBody = getResponseBody(p2)
	local next_cursor = if responseBody ~= nil then responseBody.next_cursor else nil
	local conversationCount
	if responseBody ~= nil and responseBody.conversations ~= nil then
		conversationCount = #responseBody.conversations
	else
		conversationCount = 0
	end

	local flag = next_cursor == nil or next_cursor == ""
	local listStatus = p.getListStatus(false)
	upsertConversationResponses(p, responseBody) -- inferred equivalent call

	p.setListStatus({
		isFetchingConversations = false,
		isFetchingNextPage = false,
		hasFetchedInitialPage = if isInitialCursor(cursor) then true else listStatus.hasFetchedInitialPage, -- inferred equivalent call
		oldestConversationIsFetched = flag,
		isExhausted = flag,
		nextCursor = if flag then Cryo.None else next_cursor,
		error = Cryo.None,
	})

	return {
		cursor = cursor,
		nextCursor = next_cursor,
		conversationCount = conversationCount,
		responseBody = responseBody,
	}
end

local function ingestFailure(p, err)
	p.setListStatus({
		isFetchingConversations = false,
		isFetchingNextPage = false,
		error = err,
	})
end

return {
	beginFetch = beginFetch,
	ingestSuccess = ingestSuccess,
	ingestFailure = ingestFailure,
	ingestConversationResponses = upsertConversationResponses,
	ingestConversationDetails = upsertConversationResponse,
}