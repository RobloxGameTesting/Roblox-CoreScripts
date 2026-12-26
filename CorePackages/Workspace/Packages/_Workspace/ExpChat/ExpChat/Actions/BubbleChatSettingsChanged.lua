local parent = script:FindFirstAncestor("ExpChat").Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function(property: string, value)
	return {
		property = property,
		value = value,
	}
end)