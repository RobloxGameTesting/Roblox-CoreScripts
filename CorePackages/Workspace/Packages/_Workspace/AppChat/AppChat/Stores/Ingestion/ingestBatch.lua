local AppChat = script:FindFirstAncestor("AppChat")

local Types = require(AppChat.MessageData.Types)
local GetConversationMessageStore = require(AppChat.Stores.GetConversationMessageStore)
local GetConversationMessageListStore = require(AppChat.Stores.GetConversationMessageListStore)
local IngestOperation = require(script.Parent.IngestOperation)

local function ingestBatch(p: string, items, p2, p3: string?)
	local conversationMessageStore = GetConversationMessageStore(false)
	local conversationMessageListStore = GetConversationMessageListStore(false)

	local byId = {}
	local result = {}

	for _, item in items do
		if item and item.id then
			byId[item.id] = item
			table.insert(result, item.id)
		end
	end

	if next(byId) ~= nil then
		conversationMessageStore.upsertMessages(byId)
	end

	if p2 == IngestOperation.AppendAndAdvanceCursor then
		conversationMessageListStore.receivePage(p, result, p3)
	elseif p2 == IngestOperation.Append then
		if #result > 0 then
			conversationMessageListStore.appendMessages(p, result)
		end
	elseif #result > 0 then
		conversationMessageListStore.prependMessages(p, result)
	end

	return result
end

return ingestBatch