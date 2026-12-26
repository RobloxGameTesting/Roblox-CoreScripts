local parent = script.Parent.Parent
local parent2 = parent.Parent
local React = require(parent2.React)

local v = {}

local context = React.createContext(v)

return context