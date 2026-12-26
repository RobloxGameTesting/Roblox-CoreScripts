local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local DefaultAnalytics = require(script.Parent.DefaultAnalytics)

return React.createContext(DefaultAnalytics)