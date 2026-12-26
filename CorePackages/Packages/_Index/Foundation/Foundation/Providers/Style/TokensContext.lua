local parent = script.Parent
local Foundation = script:FindFirstAncestor("Foundation")
local foundationParent = Foundation.Parent

local Tokens = require(parent.Tokens)

local React = require(foundationParent.React)

return (React.createContext({}))