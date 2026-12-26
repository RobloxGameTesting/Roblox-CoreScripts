local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local t = require(parent5.t)

local validateFontFace = require(script.Parent.validateFontFace)

return t.strictInterface({
	RelativeSize = t.numberMinExclusive(0),
	RelativeMinSize = t.numberMinExclusive(0),
	Font = t.union(t.EnumItem, validateFontFace),
	FontFace = t.optional(validateFontFace),
})