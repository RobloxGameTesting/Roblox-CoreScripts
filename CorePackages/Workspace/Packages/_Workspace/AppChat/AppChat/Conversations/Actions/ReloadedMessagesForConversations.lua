local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Rodux = require(parent.Rodux)

local actionCreator = Rodux.makeActionCreator(script.Name, function(conversationIds)
	return { conversationIds = conversationIds }
end)
return actionCreator