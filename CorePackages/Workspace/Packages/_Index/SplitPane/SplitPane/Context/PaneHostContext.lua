local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent
local React = require(parent.React)

return React.createContext(nil)