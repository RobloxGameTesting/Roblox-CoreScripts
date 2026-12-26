local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local parent = AvatarExperienceCommon.Parent

local avatarScreen = require(parent.AvatarExperienceNavigation).Enums.AvatarScreen

local set = { [avatarScreen.BackgroundGeneration] = true }

local function isVRHiddenRobuxBalanceScreen(key: string?): boolean
	return key ~= nil and set[key] == true
end

return isVRHiddenRobuxBalanceScreen