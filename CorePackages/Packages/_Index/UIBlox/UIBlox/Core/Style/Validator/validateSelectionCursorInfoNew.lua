local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local t = require(parent4.Parent.t)

return t.strictInterface({
	Color = t.Color3,
	AnimatedColor = t.Color3,
	Transparency = t.numberConstrained(0, 1),
	GradientRotationSpeed = t.number,
	GradientColorSequence = t.ColorSequence,
	GradientTransparencySequence = t.NumberSequence,
	Rotation = t.number,
})