local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local UnifiedEventEnums = require(parent.UnifiedEventEnums)
local UnifiedLoggingSurface = AvatarExperienceNavigation.Enums.UnifiedLoggingSurface

local ImpressionEnums = require(AvatarExperienceAnalytics.Enums.ImpressionEnums)
local MarketplaceSurfaceType = ImpressionEnums.MarketplaceSurfaceType

local dict = {
	[MarketplaceSurfaceType.HOMEPAGE] = UnifiedLoggingSurface.CATALOG,
	[MarketplaceSurfaceType.SEARCH] = UnifiedLoggingSurface.SEARCH_RESULTS,
	[MarketplaceSurfaceType.ITEM_DETAIL] = UnifiedLoggingSurface.ITEM_DETAILS,
	[MarketplaceSurfaceType.COMMUNITY_PROFILE] = UnifiedLoggingSurface.COMMUNITY_PROFILE,
	[MarketplaceSurfaceType.USER_PROFILE] = UnifiedLoggingSurface.USER_PROFILE,
	[MarketplaceSurfaceType.DISCOVERY_HOMEPAGE] = UnifiedLoggingSurface.DISCOVERY_HOMEPAGE,
	[MarketplaceSurfaceType.DISCOVERY_SEARCH_RESULTS] = UnifiedLoggingSurface.DISCOVERY_SEARCH_RESULTS,
	[MarketplaceSurfaceType.USER_LIBRARY] = UnifiedLoggingSurface.USER_LIBRARY,
}

local set = {}
for _, key in MarketplaceSurfaceType do
	set[key] = true
end
local marketplaceUnifiedSurfaceNumberSet = {}
local MarketplaceUnifiedSurfaceNumbers = UnifiedEventEnums.MarketplaceUnifiedSurfaceNumbers
for _, marketplaceUnifiedSurfaceNumber in MarketplaceUnifiedSurfaceNumbers do
	if not set[marketplaceUnifiedSurfaceNumber] then
		marketplaceUnifiedSurfaceNumberSet[marketplaceUnifiedSurfaceNumber] = true
	end
end

local function mapMarketplaceSurfaceToUnifiedLoggingSurface(key: number?)
	if key == nil then
		return nil
	end
	local entry = dict[key]
	if entry ~= nil then
		return entry
	end

	if marketplaceUnifiedSurfaceNumberSet[key] then
		return UnifiedEventEnums.toMarketplaceUnifiedSurface(key)
	end
	return nil
end

return mapMarketplaceSurfaceToUnifiedLoggingSurface