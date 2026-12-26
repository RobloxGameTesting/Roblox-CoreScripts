local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local UnifiedEventLogConstants = require(script.Parent.UnifiedEventLogConstants)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local UnifiedEventEnums = require(parent.UnifiedEventEnums)
local AvatarScreenProperties = AvatarExperienceNavigation.AvatarRoute.AvatarScreenProperties

local function resolveClickSurface(instance, p)
	if instance:GetAttribute(UnifiedEventLogConstants.ATTRIBUTE_PREFIX .. "surface") ~= nil then
		return nil
	end
	if not p or not p.current or not p.opaque then
		return nil
	end

	local avatarScreenProperty = AvatarScreenProperties[p.opaque.name]
	if avatarScreenProperty and avatarScreenProperty.analyticsData then
		return avatarScreenProperty.analyticsData.unifiedLoggingSurface
	end
	return nil
end

return resolveClickSurface