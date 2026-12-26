local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local t = require(parent5.t)

local validateFont = require(parent.validateFont)
local validateSettings = require(parent.validateSettings)
local validateTheme = require(parent.validateTheme)

local strictInterface = t.strictInterface({
	Theme = t.optional(validateTheme),
	Font = t.optional(validateFont),
	Tokens = t.optional(t.any),
	Settings = t.optional(validateSettings),
})
return strictInterface