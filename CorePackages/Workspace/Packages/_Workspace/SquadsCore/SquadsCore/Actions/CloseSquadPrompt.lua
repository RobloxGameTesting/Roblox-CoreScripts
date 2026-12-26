local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function()
	return {}
end)