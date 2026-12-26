local AppChat = script:FindFirstAncestor("AppChat")
local result = require(AppChat.Logger):new(script.Name)
local createConversation = require(script.Parent.createConversation)
local getOtherParticipants = require(AppChat.Conversations.getOtherParticipants)
local ConversationChannels = require(AppChat.Models.ConversationChannels)
local FriendConversationCreated = require(AppChat.Conversations.Actions.FriendConversationCreated)

local function createFriendConversation(oldFriendConversationId: string, p)
	return function(object)
		local state = object:getState()

		local conversation = state.ChatAppReducer.Conversations[oldFriendConversationId]
		if not conversation then
			result:error(
				"Could not find friendConversationId {} in store state. Unable to create converstation.",
				oldFriendConversationId
			)
			return
		end

		local otherParticipants = getOtherParticipants(conversation, state.LocalUserId)
		if #otherParticipants > 1 then
			result:error(
				"friendConversationId {} has more than 2 participants. Unable to create one-to-one conversation.",
				oldFriendConversationId
			)
			return
		end

		local otherParticipant = tostring(otherParticipants[1])

		return object:dispatch(
			createConversation(
				"one_to_one",
				{ otherParticipant },
				p,
				"userSentMessageToFriendPlaceholder"
			)
		)
			:tap(function(p)
				object:dispatch(FriendConversationCreated({
					newConversationId = p.id,
					oldFriendConversationId = oldFriendConversationId,
				}))
			end)
	end
end

return createFriendConversation