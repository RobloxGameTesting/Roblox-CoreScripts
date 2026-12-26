local parent = script.Parent
local parent2 = parent.Parent

return {
	Analytics = require(parent2.Analytics),
	Logging = require(parent2.AppCommonLib).Logging,
}