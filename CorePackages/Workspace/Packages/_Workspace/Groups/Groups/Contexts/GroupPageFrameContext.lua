local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent
local React = require(parent.React)

local Types = require(Groups.Common.Types)

return React.createContext(nil)