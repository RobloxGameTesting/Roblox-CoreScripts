local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local makeActionCreator = require(parent.Rodux).makeActionCreator
return makeActionCreator(script.Name, function(conversationId, userId, value)
	return {
		conversationId = conversationId,
		userId = userId,
		value = value,
	}
end)