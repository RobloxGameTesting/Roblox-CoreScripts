local UserLib = script:FindFirstAncestor("UserLib")
local parent = UserLib.Parent

local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(isUnder13)
	return { isUnder13 = isUnder13 }
end)