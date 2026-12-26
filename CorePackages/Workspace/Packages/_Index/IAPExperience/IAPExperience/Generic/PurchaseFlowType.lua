local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local enumerate = require(parent3.enumerate)

local v = { Subscription = "Subscription" }

local result = enumerate(script.Name, v)

return result