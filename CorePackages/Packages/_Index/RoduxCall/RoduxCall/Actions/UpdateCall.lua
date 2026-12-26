local RoduxCall = script:FindFirstAncestor("RoduxCall")
local parent = RoduxCall.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function(call)
	return {
		payload = { call = call },
	}
end)