local RoduxCall = script:FindFirstAncestor("RoduxCall")
local parent = RoduxCall.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function()
	return { payload = {} }
end)