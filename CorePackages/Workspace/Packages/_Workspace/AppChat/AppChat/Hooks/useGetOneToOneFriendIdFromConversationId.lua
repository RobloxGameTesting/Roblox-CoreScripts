local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local useGetConversationFromId = require(AppChat.Hooks.useGetConversationFromId)
local getOtherParticipants = require(AppChat.Conversations.getOtherParticipants)

return function(p: string?)
	local localUserId = useLocalUserId()
	local getConversationFromId = useGetConversationFromId(p)

	if not p or not localUserId then
		return nil
	end

	if not getConversationFromId then
		return nil
	end

	if getConversationFromId.type ~= "one_to_one" then
		return nil
	end

	local otherParticipants = getOtherParticipants(getConversationFromId, localUserId)
	if #otherParticipants ~= 1 then
		return nil
	end

	return otherParticipants[1]
end