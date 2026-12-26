local AppChat = script:FindFirstAncestor("AppChat")
local ConversationChannels = require(AppChat.Models.ConversationChannels)
local Conversation = require(AppChat.Models.Conversation)

local function set(value, key, value2) -- 2 equivalent calls inferred from this helper
	if value[key] == value2 then
		return value
	end
	local clone = table.clone(value)
	clone[key] = value2
	return clone
end

local function updateConversationMessages(dict, dict2, key: string)
	local list = {}
	for k, v in dict[key]:CreateIterator() do
		if not dict2[key]:Get(k) then
			table.insert(list, v)
		end
	end
	if #list > 0 then
		dict2[key] = dict2[key]:Insert(table.unpack(list))
	end
end

local function updateConversationField(dict, dict2, key: string) -- 3 equivalent calls inferred from this helper
	if dict2[key] == nil then
		dict2[key] = dict[key]
	end
end

local function updateConversationToState(dict, data)
	if data.conversationType == Conversation.Type.ONE_TO_ONE_CONVERSATION then
		local idForFakeOneOnOne = Conversation.IdForFakeOneOnOne(data.participants)

		if dict[idForFakeOneOnOne] ~= nil and dict[idForFakeOneOnOne] ~= data then
			dict = set(dict, idForFakeOneOnOne) -- inferred equivalent call
		end
	end

	local result = set(dict, data.id, data) -- inferred equivalent call
	local entry = dict[data.id]
	local entry2 = result[data.id]
	if entry2 and entry then
		updateConversationMessages(entry, entry2, "messages")
		updateConversationMessages(entry, entry2, "sendingMessages")
		updateConversationField(entry, entry2, "previousCursor") -- inferred equivalent call
		updateConversationField(entry, entry2, "nextCursor") -- inferred equivalent call
		updateConversationField(entry, entry2, "fetchedOldestMessage") -- inferred equivalent call
	end

	return result
end

return updateConversationToState