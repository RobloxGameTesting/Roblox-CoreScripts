local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local React = require(parent5.React)

local keyLabel = parent3.Menu.KeyLabel
local Types = require(keyLabel.Types)
local StyleTypes = require(parent3.Style.StyleTypes)

return {}