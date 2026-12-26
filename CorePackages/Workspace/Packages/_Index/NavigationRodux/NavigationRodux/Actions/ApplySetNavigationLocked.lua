local NavigationRodux = script:FindFirstAncestor("NavigationRodux")
local parent = NavigationRodux.Parent

local makeActionCreator = require(parent.Rodux).makeActionCreator
local ArgCheck = require(parent.ArgCheck)

return makeActionCreator(script.Name, function(p)
	return {
		locked = ArgCheck.isType(p, "boolean", "locked"),
	}
end)