local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local t = require(parent5.t)

local validateImageSetData = require(parent.validateImageSetData)

return t.union(t.string, validateImageSetData)