local RoactUtils = script:FindFirstAncestor("RoactUtils")
local parent = RoactUtils.Parent
local React = require(parent.React)

local types = require(script.Parent.types)

return React.createContext(nil)