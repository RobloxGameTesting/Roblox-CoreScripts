local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Types = require(script.Parent.Types)

local context = React.createContext(nil)
context.displayName = "WidgetsContext"

return context