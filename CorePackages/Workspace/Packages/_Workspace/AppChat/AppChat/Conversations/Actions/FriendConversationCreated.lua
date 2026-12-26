local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(p)
	return {
		newConversationId = p.newConversationId,
		oldFriendConversationId = p.oldFriendConversationId,
	}
end)