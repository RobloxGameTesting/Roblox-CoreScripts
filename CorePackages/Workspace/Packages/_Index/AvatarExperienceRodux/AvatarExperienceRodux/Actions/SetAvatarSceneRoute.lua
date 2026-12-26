local AvatarExperienceRodux = script:FindFirstAncestor("AvatarExperienceRodux")
local parent = AvatarExperienceRodux.Parent
local Rodux = require(parent.Rodux)
local ArgCheck = require(parent.ArgCheck)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)

return Rodux.makeActionCreator(script.Name, function(avatarRoute)
	ArgCheck.isType(avatarRoute, "table", "avatarRoute")
	return { avatarRoute = avatarRoute }
end)