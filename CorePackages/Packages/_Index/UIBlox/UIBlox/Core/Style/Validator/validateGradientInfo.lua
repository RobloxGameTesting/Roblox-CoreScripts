local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local t = require(parent5.t)

return t.strictInterface({
	Color = t.ColorSequence,
	Transparency = t.NumberSequence,
	Rotation = t.number,
	Offset = t.optional(t.Vector2),
})