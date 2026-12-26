local AvatarExperienceNavigation = script:FindFirstAncestor("AvatarExperienceNavigation")
local parent = AvatarExperienceNavigation.Parent
local React = require(parent.React)
local ArgCheck = require(parent.ArgCheck)
local AvatarRouteContext = require(AvatarExperienceNavigation.AvatarRoute.Context.AvatarRouteContext)
local Types = require(AvatarExperienceNavigation.AvatarRoute.Types)

local function useAvatarRoute()
	local avatarRoute = React.useContext(AvatarRouteContext)
	return ArgCheck.isNotNil(avatarRoute, "AvatarRouteContext")
end

return useAvatarRoute