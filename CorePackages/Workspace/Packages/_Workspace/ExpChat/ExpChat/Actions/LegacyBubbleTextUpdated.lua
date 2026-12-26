local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function(messageId: string, newText: string)
	return {
		messageId = messageId,
		newText = newText,
	}
end)