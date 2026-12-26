local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local React = require(parent.React)
local AppCommonLib = require(parent.AppCommonLib)

local context = React.createContext(nil)

return context