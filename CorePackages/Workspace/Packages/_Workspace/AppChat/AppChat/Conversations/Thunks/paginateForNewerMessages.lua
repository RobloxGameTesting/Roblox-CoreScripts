local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local AppChatNetworking = require(parent.AppChatNetworking)
local FFlagAppChatEnableReactions = require(parent.SharedFlags).FFlagAppChatEnableReactions

local result = require(AppChat.Logger):new("AppChat.paginateForNewerMessages")

local ConversationChannels = require(AppChat.Models.ConversationChannels)
local GetMessageReactionsStore = require(AppChat.Stores.GetMessageReactionsStore)

local defineFastInt = game:DefineFastInt("AppChatNewMessageFetchMaxDepth", 10)

local function isMessageAlreadyInConversation(p, id: string): boolean -- 1 equivalent call inferred from this helper
	return p.messages:Get(id) ~= nil
end

local function fetchOlderMessages(p, p2, depth: number) -- 1 equivalent call inferred from this helper
	return function(object)
		if FFlagAppChatEnableReactions and p2.responseBody then
			GetMessageReactionsStore(false).ingestMessageReactions(p2.responseBody.messages)
		end

		if depth >= defineFastInt then
			result:warning("Reached max depth {} of fetching new messages", defineFastInt)
			return
		end

		local responseBody = p2.responseBody
		if not responseBody then
			return
		end

		local messages = responseBody.messages

		local id = messages and #messages > 0 and messages[#messages].id or nil
		if id == nil then
			result:warning("No messages in response")
			return
		end
		assert(id, "FFlagLuauTinyControlFlowAnalysis")

		local next_cursor = responseBody.next_cursor and responseBody.next_cursor ~= "" and responseBody.next_cursor
			or nil

		if next_cursor == nil then
			result:debug("No more messages to fetch")
			return
		end

		if isMessageAlreadyInConversation(p, id) then -- inferred equivalent call
			result:debug("Last message already in conversation, we've caught up")
			return
		end

		result:trace("Fetching for the next page of messages using cursor: {}", next_cursor)

		return object:dispatch(AppChatNetworking.rodux.GetOlderMessages.API(p.id, next_cursor))
			:andThen(function(p3)
				return object:dispatch(fetchOlderMessages(p, p3, depth + 1))
			end)
			:catch(function(err)
				result:warning("AppChatNetworking failure in fetchOlderMessages of refreshing new messages: {}", err)
			end)
	end
end

return function(p)
	return function(object)
		result:info("Starting to fetch newest messages for conversation: {}", p.id)

		return object:dispatch(AppChatNetworking.rodux.GetOlderMessages.API(p.id, nil))
			:andThen(function(p2)
				return object:dispatch(fetchOlderMessages(p, p2, 0)) -- inferred equivalent call
			end)
			:catch(function(err)
				result:warning("AppChatNetworking failure in refreshing first batch of new messages: {}", err)
			end)
	end
end