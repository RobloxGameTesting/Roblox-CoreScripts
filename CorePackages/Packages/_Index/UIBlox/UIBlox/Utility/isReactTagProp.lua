local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local t = require(parent3.t)

return t.optional(t.string)