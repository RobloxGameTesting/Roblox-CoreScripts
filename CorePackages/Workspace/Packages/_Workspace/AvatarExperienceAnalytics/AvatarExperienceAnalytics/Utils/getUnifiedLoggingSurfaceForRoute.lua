local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local UnifiedEventEnums = require(parent.UnifiedEventEnums)
local AvatarScreenProperties = AvatarExperienceNavigation.AvatarRoute.AvatarScreenProperties
local UnifiedLoggingSurface = AvatarExperienceNavigation.Enums.UnifiedLoggingSurface

local getUnifiedLoggingSurface = require(script.Parent.getUnifiedLoggingSurface)

local FFlagAXUnifiedEventStrictPayloads = AvatarExperienceFlags.FFlagAXUnifiedEventStrictPayloads

local function getUnifiedLoggingSurfaceForRoute(p)
	if p == nil then
		if FFlagAXUnifiedEventStrictPayloads then
			return UnifiedLoggingSurface.UNDEFINED_SURFACE
		end
		return nil
	end
	local name = if p.current then p.current.name else nil
	local avatarScreenProperty = if name then AvatarScreenProperties[name] else nil
	local unifiedLoggingSurface
	if avatarScreenProperty and avatarScreenProperty.analyticsData then
		unifiedLoggingSurface = avatarScreenProperty.analyticsData.unifiedLoggingSurface
	end

	if avatarScreenProperty and avatarScreenProperty.isTransparent and unifiedLoggingSurface ~= nil then
		return unifiedLoggingSurface
	end
	if FFlagAXUnifiedEventStrictPayloads then
		local unifiedLoggingSurface2 = getUnifiedLoggingSurface(p)
		if unifiedLoggingSurface2 ~= UnifiedLoggingSurface.UNDEFINED_SURFACE then
			return unifiedLoggingSurface2
		elseif unifiedLoggingSurface ~= nil then
			return unifiedLoggingSurface
		end
		return UnifiedLoggingSurface.UNDEFINED_SURFACE
	end

	return getUnifiedLoggingSurface(p) or unifiedLoggingSurface
end

return getUnifiedLoggingSurfaceForRoute