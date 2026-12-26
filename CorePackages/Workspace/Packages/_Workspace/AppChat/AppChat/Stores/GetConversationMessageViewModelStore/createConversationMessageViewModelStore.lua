local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Signals = require(parent.Signals)

local Types = require(AppChat.MessageData.Types)
local Enums = require(AppChat.MessageData.Enums)
local FFlagAppChatParseMessageTimestampsOnce = require(AppChat.Flags.FFlagAppChatParseMessageTimestampsOnce)
local FFlagAppChatGroupedVariantNeighbourIds = require(AppChat.Flags.FFlagAppChatGroupedVariantNeighbourIds)
local parseIsoDateUnixMillis = require(AppChat.Utils.parseIsoDateUnixMillis)

local createConversationMessageStore = require(script.Parent.Parent.GetConversationMessageStore.createConversationMessageStore)

local createConversationMessageListStore = require(script.Parent.Parent.GetConversationMessageListStore.createConversationMessageListStore)

local GroupedMessageVariant = Enums.GroupedMessageVariant
local MessageStatus = Enums.MessageStatus
local MessageType = Enums.MessageType
local MessageVisibility = Enums.MessageVisibility

local function isChatMessage(p): boolean -- 3 equivalent calls inferred from this helper
	if p == nil then
		return false
	end
	return p.type == MessageType.User
end

local function parseTimestamp(created_at: string?) -- 2 equivalent calls inferred from this helper
	if created_at == nil then
		return nil
	end
	local dateTime = DateTime.fromIsoDate(created_at)
	if dateTime then
		return dateTime.UnixTimestamp
	end
	return nil
end

local function getCreatedAtUnixTimestamp(p): number? -- 2 equivalent calls inferred from this helper
	local unixMillis = p.createdAtUnixMillis
	if unixMillis == nil then
		unixMillis = parseIsoDateUnixMillis(p.created_at)
	end
	if unixMillis == nil then
		return nil
	end
	return math.floor(unixMillis / 1000)
end

local function timeDiffExceedsThreshold(a, b): boolean
	if a == nil or b == nil then
		return false
	end

	local timestamp
	if FFlagAppChatParseMessageTimestampsOnce then
		timestamp = getCreatedAtUnixTimestamp(a) -- inferred equivalent call
	else
		timestamp = parseTimestamp(a.created_at) -- inferred equivalent call
	end

	local timestamp2
	if FFlagAppChatParseMessageTimestampsOnce then
		timestamp2 = getCreatedAtUnixTimestamp(b) -- inferred equivalent call
	else
		timestamp2 = parseTimestamp(b.created_at) -- inferred equivalent call
	end
	return timestamp ~= nil and timestamp2 ~= nil and math.abs(timestamp - timestamp2) > 300
end

local function isModeratedMessage(p): boolean -- 2 equivalent calls inferred from this helper
	return p ~= nil and p.status == MessageStatus.Moderated
end

local function isHiddenMessage(p): boolean -- 2 equivalent calls inferred from this helper
	return p ~= nil and p.visibility == MessageVisibility.Hidden
end

local function isReplyMessage(message): boolean -- 2 equivalent calls inferred from this helper
	return message ~= nil and message.replies_to ~= nil
end

local function canGroupWithAdjacent(message, message2)
	return message2 ~= nil
		and isChatMessage(message2) -- inferred equivalent call
		and message2.sender_user_id == message.sender_user_id
		and not isHiddenMessage(message) -- inferred equivalent call
		and not isHiddenMessage(message2) -- inferred equivalent call
		and not isModeratedMessage(message) -- inferred equivalent call
		and not isModeratedMessage(message2) -- inferred equivalent call
		and not timeDiffExceedsThreshold(message2, message)
end

local function computeGroupedVariant(message, message2, message3)
	if not isChatMessage(message) then -- inferred equivalent call
		return nil
	end

	local v = canGroupWithAdjacent(message, message2) and not isReplyMessage(message2) -- inferred equivalent call
	local v2 = canGroupWithAdjacent(message, message3) and not isReplyMessage(message) -- inferred equivalent call
	if not v and not v2 then
		return GroupedMessageVariant.Single
	elseif not v and v2 then
		return GroupedMessageVariant.Last
	elseif v and not v2 then
		return GroupedMessageVariant.First
	end
	return GroupedMessageVariant.Middle
end

local function createConversationMessageViewModelStore(conversationMessageStore, conversationMessageListStore)
	local dict = {}

	local function getGroupedVariant(key: string, key2: string)
		local v = dict[key2]
		if v then
			local entry = v[key]
			if entry ~= nil then
				return entry
			end
		else
			v = {}
			dict[key2] = v
		end

		local computed = Signals.createComputed(function(p)
			local messages = conversationMessageStore.messages(p)
			local message = messages[key]
			if message == nil then
				return nil
			elseif not isChatMessage(message) then -- inferred equivalent call
				return nil
			end

			if FFlagAppChatGroupedVariantNeighbourIds then
				local neighbourIds = conversationMessageListStore.getNeighbourIds(key2, key, p)
				local message2 = if neighbourIds.prevId ~= nil then messages[neighbourIds.prevId] else nil
				local message3 = if neighbourIds.nextId ~= nil then messages[neighbourIds.nextId] else nil
				return computeGroupedVariant(message, message2, message3)
			end

			if conversationMessageListStore.getIndex(key2, key, p) == nil then
				return GroupedMessageVariant.Single
			end

			local prevId = conversationMessageListStore.getPrevId(key2, key, p)
			local nextId = conversationMessageListStore.getNextId(key2, key, p)

			local message2 = if prevId ~= nil then messages[prevId] else nil
			local message3 = if nextId ~= nil then messages[nextId] else nil

			return computeGroupedVariant(message, message2, message3)
		end)

		v[key] = computed
		return computed
	end

	local function evictConversation(key: string)
		dict[key] = nil
	end

	return {
		conversationMessageStore = conversationMessageStore,
		conversationMessageListStore = conversationMessageListStore,
		getGroupedVariant = getGroupedVariant,
		evictConversation = evictConversation,
	}
end

return createConversationMessageViewModelStore