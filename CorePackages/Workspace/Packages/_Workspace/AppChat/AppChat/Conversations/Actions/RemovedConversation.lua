local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(conversationId)
	return { conversationId = conversationId }
end)