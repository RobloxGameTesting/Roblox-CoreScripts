local parent = script:FindFirstAncestor("PageLoadTracker").Parent
local React = require(parent.React)

local createPageTracker = require(script.Parent.createPageTracker)

return React.createContext(nil)