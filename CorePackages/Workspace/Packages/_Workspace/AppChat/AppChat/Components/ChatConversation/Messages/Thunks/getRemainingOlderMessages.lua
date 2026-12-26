local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local AppChatNetworking = require(parent.AppChatNetworking)

local RoduxNetworking = require(AppChat.Http.RoduxNetworking)
local Promise = require(parent.Promise)
local result = require(AppChat.Logger):new(script.Name)

local getNewestWithNilPreviousMessageId = require(AppChat.Components.ChatConversation.Utils.getNewestWithNilPreviousMessageId)

return function(callback, key: string)
	result:info("Maybe getting older messages for {}", key)
	return function(object)
		local chatAppReducer = object:getState().ChatAppReducer
		if not chatAppReducer or not chatAppReducer.Conversations then
			return Promise.resolve()
		end

		local conversation = chatAppReducer.Conversations[key]

		local status = AppChatNetworking.rodux.GetOlderMessages.getStatus(object:getState(), key)

		local isFetching = status == RoduxNetworking.Enum.NetworkStatus.Fetching
		if not conversation then
			result:info("Canceling since conversation id {} is not in local state", key)
			return Promise.resolve()
		elseif isFetching then
			result:info("Canceling since we are already fetching older messages for conversation id {}", key)
			return Promise.resolve()
		elseif conversation.fetchedOldestMessage then
			result:info(
				"Canceling since we have already fetched the oldest message for conversation id {}",
				key
			)
			return Promise.resolve()
		end

		local newest = getNewestWithNilPreviousMessageId(conversation.messages)
		return callback(key, newest, conversation.nextCursor)
	end
end