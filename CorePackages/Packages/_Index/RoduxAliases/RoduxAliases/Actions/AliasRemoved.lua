local RoduxAliases = script:FindFirstAncestor("RoduxAliases")
local parent = RoduxAliases.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function(userId)
	return {
		payload = { userId = userId },
	}
end)