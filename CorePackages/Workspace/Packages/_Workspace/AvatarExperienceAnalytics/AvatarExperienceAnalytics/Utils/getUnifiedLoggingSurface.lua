local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local UnifiedEventEnums = require(parent.UnifiedEventEnums)
local AvatarScreenProperties = AvatarExperienceNavigation.AvatarRoute.AvatarScreenProperties
local UnifiedLoggingSurface = AvatarExperienceNavigation.Enums.UnifiedLoggingSurface

local FFlagAXUnifiedEventStrictPayloads = AvatarExperienceFlags.FFlagAXUnifiedEventStrictPayloads

local function getUnifiedLoggingSurface(p)
	local avatarScreenProperty
	if p and p.opaque then
		avatarScreenProperty = AvatarScreenProperties[p.opaque.name]
	end

	local unifiedLoggingSurface
	if avatarScreenProperty and avatarScreenProperty.analyticsData then
		unifiedLoggingSurface = avatarScreenProperty.analyticsData.unifiedLoggingSurface
	end

	return unifiedLoggingSurface
		or (if FFlagAXUnifiedEventStrictPayloads then UnifiedLoggingSurface.UNDEFINED_SURFACE else nil)
end

return getUnifiedLoggingSurface