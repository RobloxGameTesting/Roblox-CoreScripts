local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function(messageData)
	return { messageData = messageData }
end)