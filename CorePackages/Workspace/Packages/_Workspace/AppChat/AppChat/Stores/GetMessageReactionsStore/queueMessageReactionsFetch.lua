local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Promise = require(parent.Promise)

local FIntAppChatReactionsRefetchDebounceMs = require(AppChat.Flags.FIntAppChatReactionsRefetchDebounceMs)
local fetchMessageReactions = require(script.Parent.fetchMessageReactions)

local dict = {}

local function fetchBatch(key: string, messageIds)
	dict[key] = nil

	local messageReactions = {}
	for i = 1, #messageIds, 20 do
		local min = math.min(i + 20 - 1, #messageIds)
		table.insert(messageReactions, fetchMessageReactions(key, table.move(messageIds, i, min, 1, {})))
	end
	return Promise.all(messageReactions)
end

local function queueMessageReactionsFetch(key: string, messageId: string)
	local v = dict[key]
	if v == nil then
		local messageIds = {}
		local v2 = {
			messageIds = messageIds,
			promise = Promise.new(function(resolve)
				task.delay(FIntAppChatReactionsRefetchDebounceMs / 1000, resolve)
			end):andThen(function()
				return fetchBatch(key, messageIds)
			end),
		}
		dict[key] = v2
		v = v2
	end

	if not table.find(v.messageIds, messageId) then
		table.insert(v.messageIds, messageId)
	end
	return v.promise
end

return queueMessageReactionsFetch