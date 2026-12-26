local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local reloadMessagesForConversations = require(script.Parent.reloadMessagesForConversations)

local function reloadAllMessages()
	return function(object)
		local state = object:getState()
		local conversations = state.ChatAppReducer.Conversations
		return object:dispatch(reloadMessagesForConversations(Cryo.Dictionary.keys(conversations)))
	end
end
return reloadAllMessages