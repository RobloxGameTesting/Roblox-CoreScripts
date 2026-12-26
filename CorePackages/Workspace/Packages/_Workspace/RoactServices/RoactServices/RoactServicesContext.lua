local parent = script.Parent
local parent2 = parent.Parent
local Roact = require(parent2.Roact)

local RoactServicesTypes = require(script.Parent.RoactServicesTypes)

local context = Roact.createContext(nil)

return context