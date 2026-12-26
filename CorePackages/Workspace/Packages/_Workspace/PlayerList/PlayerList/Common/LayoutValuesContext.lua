local parent = script.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local CreateLayoutValues = require(script.Parent.CreateLayoutValues)

local context = React.createContext({})

return context