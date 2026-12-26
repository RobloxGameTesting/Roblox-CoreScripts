local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

return React.createContext({
	requestOverlay = function() end,
	instance = nil,
	screen = nil,
})