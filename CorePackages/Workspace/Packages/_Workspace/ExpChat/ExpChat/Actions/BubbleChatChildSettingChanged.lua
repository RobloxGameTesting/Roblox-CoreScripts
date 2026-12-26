local parent = script:FindFirstAncestor("ExpChat").Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function(childName: string, property: string, value)
	return {
		childName = childName,
		property = property,
		value = value,
	}
end)