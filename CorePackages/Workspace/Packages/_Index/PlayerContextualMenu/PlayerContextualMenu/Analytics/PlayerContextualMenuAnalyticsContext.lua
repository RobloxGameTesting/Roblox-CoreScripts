local parent = script.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local Dash = require(parent2.Dash)

return React.createContext({ fireEvent = Dash.noop })