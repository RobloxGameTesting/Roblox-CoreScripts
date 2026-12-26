local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local ConversationChannels = require(AppChat.Models.ConversationChannels)
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local useGetConversationFromId = require(AppChat.Hooks.useGetConversationFromId)
local useGetOneToOneFriendIdFromConversationId = require(AppChat.Hooks.useGetOneToOneFriendIdFromConversationId)

local function useCallbackWithDynamicConversationId(callback, p: string)
	local getConversationFromId = useGetConversationFromId(p)

	local getOneToOneFriendIdFromConversationId = useGetOneToOneFriendIdFromConversationId(p)

	local v = getConversationFromId
		and getConversationFromId.source == "friends"
		and getOneToOneFriendIdFromConversationId
	local v2 = getConversationFromId and getConversationFromId.source ~= "friends" and p
	return React.useCallback(function(options)
		return callback((Cryo.Dictionary.union(options or {}, {
			conversationId = if v2 then p else nil,
			friendId = if v then getOneToOneFriendIdFromConversationId else nil,
		})))
	end, { callback, p, v, v2, getOneToOneFriendIdFromConversationId }), getConversationFromId ~= nil
end

return useCallbackWithDynamicConversationId