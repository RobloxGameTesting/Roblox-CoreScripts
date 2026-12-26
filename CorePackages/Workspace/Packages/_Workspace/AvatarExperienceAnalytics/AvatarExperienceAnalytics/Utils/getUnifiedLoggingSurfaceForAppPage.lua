local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local UnifiedEventEnums = require(parent.UnifiedEventEnums)
local AvatarScreenProperties = AvatarExperienceNavigation.AvatarRoute.AvatarScreenProperties

local function getUnifiedLoggingSurfaceForAppPage(value)
	if typeof(value) ~= "string" or value == "" then
		return nil
	end
	local avatarScreenProperty = AvatarScreenProperties[value]
	if avatarScreenProperty and avatarScreenProperty.analyticsData then
		return avatarScreenProperty.analyticsData.unifiedLoggingSurface
	end
	return nil
end

return getUnifiedLoggingSurfaceForAppPage