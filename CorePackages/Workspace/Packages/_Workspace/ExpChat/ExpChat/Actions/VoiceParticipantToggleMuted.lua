local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function(userId, isMuted: boolean)
	return {
		userId = tostring(userId),
		isMuted = isMuted,
	}
end)