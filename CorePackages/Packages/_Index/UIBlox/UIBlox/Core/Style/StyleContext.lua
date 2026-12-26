local parent = script.Parent
local parent2 = parent.Parent.Parent

local StyleTypes = require(parent2.App.Style.StyleTypes)
local parent3 = parent2.Parent
local Roact = require(parent3.Roact)

return Roact.createContext(nil)