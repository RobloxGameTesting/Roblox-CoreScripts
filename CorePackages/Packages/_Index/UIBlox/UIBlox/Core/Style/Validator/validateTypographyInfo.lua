local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local t = require(parent5.t)

local validateFontFace = require(script.Parent.validateFontFace)

return t.strictInterface({
	Font = t.union(t.EnumItem, validateFontFace),
	FontSize = t.numberMinExclusive(0),
	LineHeight = t.numberMinExclusive(0),
	LetterSpacing = t.number,
})