local Responsive = script:FindFirstAncestor("Responsive")
local parent = Responsive.Parent
local React = require(parent.React)

return React.createContext(nil)