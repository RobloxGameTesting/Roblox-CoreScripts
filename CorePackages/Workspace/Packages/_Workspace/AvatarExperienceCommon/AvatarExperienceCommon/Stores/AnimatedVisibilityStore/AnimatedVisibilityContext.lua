local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local React = require(parent.React)

local createAnimatedVisibilityStore = require(script.Parent.createAnimatedVisibilityStore)

local context = React.createContext(nil)

return context