local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function()
	return {}
end)