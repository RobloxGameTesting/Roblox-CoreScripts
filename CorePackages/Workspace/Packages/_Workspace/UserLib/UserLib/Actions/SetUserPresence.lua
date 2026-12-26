local UserLib = script:FindFirstAncestor("UserLib")
local parent = UserLib.Parent

local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(userId, presence, lastLocation)
	return {
		userId = tostring(userId),
		presence = presence,
		lastLocation = lastLocation,
	}
end)