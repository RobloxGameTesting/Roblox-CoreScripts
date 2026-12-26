local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local AppChatNetworking = require(parent.AppChatNetworking)

local getDeepValue = require(AppChat.Utils.getDeepValue)
local ConversationChannels = require(AppChat.Models.ConversationChannels)
local hasConversationChanged = require(AppChat.Conversations.hasConversationChanged)
local getShouldRefetchMessages = require(AppChat.Conversations.getShouldRefetchMessages)

local result = require(AppChat.Logger):new("paginateAndRefreshConversations")

local paginateForNewerMessages = require(AppChat.Conversations.Thunks.paginateForNewerMessages)

local function paginateAndRefreshConversations(next_cursor: string?) -- 1 equivalent call inferred from this helper
	return function(object)
		local state = object:getState()

		return object:dispatch(AppChatNetworking.rodux.GetUserConversations.API(next_cursor))
			:andThen(function(p)
				local conversations = p.responseBody.conversations
				for _, conversation in conversations do
					local deepValue = getDeepValue(
						state,
						`ChatAppReducer.Conversations.{tostring(conversation.id)}`
					)
					local conversationChannels = ConversationChannels.fromChannelsApi(conversation)
					if not hasConversationChanged({ new = conversationChannels, existing = deepValue }) then
						return
					end

					local shouldRefetchMessages = getShouldRefetchMessages({
						new = conversationChannels,
						existing = deepValue,
					})
					if shouldRefetchMessages then
						result:debug("Fetching missing messages for conversation: {}", conversationChannels.id)
						object:dispatch(paginateForNewerMessages(conversationChannels))
					end
				end

				local next_cursor = p.responseBody.next_cursor
				if next_cursor and next_cursor ~= "" and typeof(next_cursor) == "string" then
					return object:dispatch(paginateAndRefreshConversations(next_cursor))
				end
			end)
			:catch(function(err)
				warn("Failure in paginateAndRefreshConversations: ", tostring(err))
				return err
			end)
	end
end

return function()
	return function(object)
		return object:dispatch(paginateAndRefreshConversations(nil)) -- inferred equivalent call
	end
end