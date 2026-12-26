local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local options = {
	id = nil,
	ready = true,
}

local context = React.createContext(options)
context.displayName = "PluginPopoverParentContext"

return context