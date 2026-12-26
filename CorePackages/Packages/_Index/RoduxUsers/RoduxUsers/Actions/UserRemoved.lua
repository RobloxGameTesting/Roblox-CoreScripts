local RoduxUsers = script:FindFirstAncestor("RoduxUsers")
local parent = RoduxUsers.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function(id)
	return {
		payload = { id = id },
	}
end)