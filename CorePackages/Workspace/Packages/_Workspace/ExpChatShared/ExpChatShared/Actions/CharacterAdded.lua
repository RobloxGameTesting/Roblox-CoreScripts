local ExpChatShared = script:FindFirstAncestor("ExpChatShared")
local parent = ExpChatShared.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function(userId, character)
	return {
		userId = tostring(userId),
		character = character,
	}
end)