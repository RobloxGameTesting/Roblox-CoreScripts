local parent = script.Parent
local foundation = parent:FindFirstAncestor("Foundation")
local foundationParent = foundation.Parent

local React = require(foundationParent.React)

return (React.createContext({}))