local parent = script.Parent
local parent2 = parent.Parent

local parent3 = parent2.Parent
local Roact = require(parent3.Roact)

local context = Roact.createContext(nil)

return context