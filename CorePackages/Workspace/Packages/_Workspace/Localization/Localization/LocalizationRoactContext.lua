local Localization = script:FindFirstAncestor("Localization")
local parent = Localization.Parent

local React = require(parent.React)

return React.createContext(nil)