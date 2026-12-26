local PlayerContextualMenu = script:FindFirstAncestor("PlayerContextualMenu")
local parent = PlayerContextualMenu.Parent
local React = require(parent.React)

local DefaultHttpRequestInstance = require(script.Parent.DefaultHttpRequestInstance)

return React.createContext(DefaultHttpRequestInstance)