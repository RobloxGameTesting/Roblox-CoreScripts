local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local DateTime = require(parent.Time).DateTime

local ConversationChannels = require(AppChat.Models.ConversationChannels)

local ConversationRoduxSeed = {}

local function hasIteratorMember(messages): boolean -- 2 equivalent calls inferred from this helper
	return type(messages) == "table" and messages.CreateIterator ~= nil
end

function ConversationRoduxSeed.isFriendsPlaceholderConversationId(text): boolean
	return type(text) == "string" and string.sub(text, 1, 8) == "friends:"
end

function ConversationRoduxSeed.isFriendsPlaceholderConversation(text, p)
	if p ~= nil then
		return p.source == ConversationChannels.Source.Friends
	end
	return ConversationRoduxSeed.isFriendsPlaceholderConversationId(text)
end

function ConversationRoduxSeed.normalizeStoreConversationForRodux(data)
	local lastUpdated = data.lastUpdated
	local dateTime
	if typeof(lastUpdated) == "DateTime" then
		dateTime = DateTime.fromUnixTimestamp(lastUpdated.UnixTimestamp)
	elseif type(lastUpdated) == "table" and typeof(lastUpdated.dateTime) == "DateTime" then
		dateTime = DateTime.fromUnixTimestamp(lastUpdated.dateTime.UnixTimestamp)
	end

	local messages
	if hasIteratorMember(data.messages) then -- inferred equivalent call
		messages = data.messages
	else
		messages = ConversationChannels.getEmptyMessages()
	end
	local sendingMessages
	if hasIteratorMember(data.sendingMessages) then -- inferred equivalent call
		sendingMessages = data.sendingMessages
	else
		sendingMessages = ConversationChannels.getEmptySendingMessages()
	end

	if dateTime == nil and messages == data.messages and sendingMessages == data.sendingMessages then
		return data
	end

	return Cryo.Dictionary.join(data, {
		lastUpdated = dateTime or lastUpdated,
		messages = messages,
		sendingMessages = sendingMessages,
	})
end

return ConversationRoduxSeed