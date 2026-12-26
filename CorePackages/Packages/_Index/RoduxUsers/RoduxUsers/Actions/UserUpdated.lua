local RoduxUsers = script:FindFirstAncestor("RoduxUsers")
local parent = RoduxUsers.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function(payload)
	return { payload = payload }
end)