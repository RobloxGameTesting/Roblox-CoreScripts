local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local AppChatNetworking = require(parent.AppChatNetworking)

local RoduxNetworking = require(AppChat.Http.RoduxNetworking)
local Promise = require(parent.Promise)
local result = require(AppChat.Logger):new(script.Name)

local getNewestWithNilPreviousMessageId = require(AppChat.Components.ChatConversation.Utils.getNewestWithNilPreviousMessageId)

local defineFastInt = game:DefineFastInt("AppChatMessageFetchRetryDelayMs", 500)

local function fetchNextBatch(object, callback, key: string, p: number, depth: number)
	if p <= depth then
		result:info("Max depth reached ({}), stopping recursive message fetching", depth)
		return Promise.resolve()
	end

	local chatAppReducer = object:getState().ChatAppReducer
	if not chatAppReducer or not chatAppReducer.Conversations then
		result:info("No conversations in state, stopping recursive message fetching")
		return Promise.resolve()
	end

	local conversation = chatAppReducer.Conversations[key]
	if not conversation then
		result:info("Conversation not found, stopping recursive message fetching")
		return Promise.resolve()
	end

	if conversation.fetchedOldestMessage then
		result:info("Already fetched oldest message, stopping recursive message fetching")
		return Promise.resolve()
	end

	local status = AppChatNetworking.rodux.GetOlderMessages.getStatus(object:getState(), key)
	local isFetching = status == RoduxNetworking.Enum.NetworkStatus.Fetching

	if isFetching then
		result:info("Messages are currently being fetched, waiting before trying again")

		return Promise.delay(defineFastInt / 1000):andThen(function()
			return fetchNextBatch(object, callback, key, p, depth)
		end)
	end

	local newest = getNewestWithNilPreviousMessageId(conversation.messages)
	result:info("Fetching batch {} of older messages for conversation {}", depth, key)

	return object:dispatch(callback(key, newest, conversation.nextCursor))
		:andThen(function()
			result:info("Fetched batch {}, continuing to fetch next batch", depth)
			return fetchNextBatch(object, callback, key, p, depth + 1)
		end)
end

return function(callback, p: string, p2: number)
	result:info("Starting to fetch all remaining older messages for conversation {}", p)
	return function(object)
		return fetchNextBatch(object, callback, p, p2, 0):catch(function(err)
			result:warning("Error fetching all remaining older messages: {}", err)
			return Promise.reject(err)
		end)
	end
end