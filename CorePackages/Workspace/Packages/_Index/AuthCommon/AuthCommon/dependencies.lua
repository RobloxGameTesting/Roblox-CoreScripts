local parent = script.Parent
local parent2 = parent.Parent

return {
	Analytics = require(parent2.Analytics),
	SharedFlags = require(parent2.SharedFlags),
}