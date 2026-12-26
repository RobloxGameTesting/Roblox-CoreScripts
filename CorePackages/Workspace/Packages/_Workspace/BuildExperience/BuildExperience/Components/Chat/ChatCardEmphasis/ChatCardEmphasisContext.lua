local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local createChatCardEmphasisStore = require(script.Parent.createChatCardEmphasisStore)

return React.createContext(nil)