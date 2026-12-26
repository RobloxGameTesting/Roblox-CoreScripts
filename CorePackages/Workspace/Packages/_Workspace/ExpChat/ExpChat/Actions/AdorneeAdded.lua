local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function(userId, character, humanoid)
	return {
		userId = tostring(userId),
		character = character,
		humanoid = humanoid,
	}
end)