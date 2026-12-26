local Style = script:FindFirstAncestor("Style")
local parent = Style.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

return React.createContext({})