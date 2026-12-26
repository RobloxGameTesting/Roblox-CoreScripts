local Style = script:FindFirstAncestor("Style")
local parent = Style.Parent
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)

return React.createContext(nil)