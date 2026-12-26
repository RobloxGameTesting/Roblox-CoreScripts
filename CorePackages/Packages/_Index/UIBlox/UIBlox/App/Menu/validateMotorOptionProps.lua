local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local t = require(parent4.t)

return t.strictInterface({
	targetValue = t.number,
	springParams = t.optional(t.strictInterface({
		frequency = t.number,
		dampingRatio = t.number,
	})),
})