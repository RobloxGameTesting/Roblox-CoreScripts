local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local SignalsExperimental = require(parent.SignalsExperimental)
local createProxy = SignalsExperimental.createProxy

local items = {
	oldestConversationIsFetched = false,
	isFetchingConversations = false,
	isFetchingNextPage = false,
	hasFetchedInitialPage = false,
	isExhausted = false,
	nextCursor = nil,
	error = nil,
}

local keys = {
	"oldestConversationIsFetched",
	"isFetchingConversations",
	"isFetchingNextPage",
	"hasFetchedInitialPage",
	"isExhausted",
	"nextCursor",
	"error",
}

local set = {}
for _, key in keys do
	set[key] = true
end

local function normalizeConversation(data)
	if data == nil or data.id == nil then
		return nil
	end

	return {
		id = tostring(data.id),
		source = data.source,
		type = data.type,
		createdAt = data.createdAt,
		clientId = data.clientId,
		initiator = data.initiator,
		participants = data.participants,
		conversationType = data.conversationType,
		title = data.title,
		titleForViewer = data.titleForViewer,
		isDefaultTitle = data.isDefaultTitle,
		lastUpdated = data.lastUpdated,
		previewMessageId = data.previewMessageId,
		previewContent = data.previewContent,
		hasUnreadMessages = data.hasUnreadMessages,
		hasGroupUp = data.hasGroupUp,
		usersTyping = data.usersTyping,
		isUserLeaving = data.isUserLeaving,
		serverState = data.serverState,
		pinnedGame = data.pinnedGame,
		moderationType = data.moderationType,
		userPendingStatus = data.userPendingStatus,
		participantPendingStatus = data.participantPendingStatus,
		callButtonEligibility = data.callButtonEligibility,
		osaAcknowledgementStatus = data.osaAcknowledgementStatus,
		userOptedIntoChatMessages = data.userOptedIntoChatMessages,
		initialLoadingStatus = data.initialLoadingStatus,
	}
end

local function mergePreservedLocalFields(data, conversation) -- 1 equivalent call inferred from this helper
	if data == nil then
		return conversation
	end

	return Cryo.Dictionary.join(conversation, {
		usersTyping = data.usersTyping,
		isUserLeaving = data.isUserLeaving,
		pinnedGame = data.pinnedGame,
	})
end

local function copyListStatus(proxy, p) -- 1 equivalent call inferred from this helper
	local result = {}
	local result2 = proxy(p)
	for _, key in keys do
		result[key] = result2[key]
	end
	return result
end

local function clearProxy(proxy) -- 3 equivalent calls inferred from this helper
	for k in proxy do
		proxy[k] = nil
	end
end

local function createConversationStore()
	local proxy = createProxy({})

	local proxy2 = createProxy({})
	local proxy3 = createProxy(table.clone(items))
	local list = {}

	local function getConversation(key: string, p)
		return proxy(p)[key]
	end

	local function getConversations(p)
		local conversations = {}
		for _, conversation in (proxy(p)) do
			if conversation ~= nil then
				table.insert(conversations, conversation)
			end
		end
		return conversations
	end

	local function getParticipantMetadata(key: string, p)
		return proxy2(p)[key]
	end

	local function getListStatus(p)
		return copyListStatus(proxy3, p) -- inferred equivalent call
	end

	local function upsertConversation(data, flag: boolean?)
		local conversation = normalizeConversation(data)
		if conversation == nil then
			return
		end

		local id = conversation.id
		proxy[id] = if flag == false then conversation else mergePreservedLocalFields(proxy[id], conversation) -- inferred equivalent call
	end

	local function removeConversation(key: string)
		proxy[key] = nil
		proxy2[key] = nil
	end

	local function setParticipantMetadata(key: string, participantMetadata)
		proxy2[key] = participantMetadata
	end

	local function setUsersTyping(key: string, usersTyping)
		local entry = proxy[key]
		if entry == nil then
			return
		end
		proxy[key] = Cryo.Dictionary.join(entry, { usersTyping = usersTyping })
	end

	local function setListStatus(items) -- 1 equivalent call inferred from this helper
		for k, item in items do
			if set[k] == true then
				proxy3[k] = if item ~= Cryo.None then item else nil
			end
		end
	end

	local function addClearListener(callback)
		table.insert(list, callback)
	end

	local function clear()
		clearProxy(proxy) -- inferred equivalent call
		clearProxy(proxy2) -- inferred equivalent call
		clearProxy(proxy3) -- inferred equivalent call
		setListStatus(items) -- inferred equivalent call
		for _, item in list do
			item()
		end
	end

	return {
		getConversation = getConversation,
		getConversations = getConversations,
		getParticipantMetadata = getParticipantMetadata,
		getListStatus = getListStatus,
		listStatus = proxy3,
		addClearListener = addClearListener,
		upsertConversation = upsertConversation,
		removeConversation = removeConversation,
		setParticipantMetadata = setParticipantMetadata,
		setUsersTyping = setUsersTyping,
		setListStatus = setListStatus,
		clear = clear,
	}
end

return createConversationStore