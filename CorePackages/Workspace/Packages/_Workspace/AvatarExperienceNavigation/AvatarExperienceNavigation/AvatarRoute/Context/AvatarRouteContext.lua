local AvatarExperienceNavigation = script:FindFirstAncestor("AvatarExperienceNavigation")
local parent = AvatarExperienceNavigation.Parent
local React = require(parent.React)

local context = React.createContext(nil)

return context