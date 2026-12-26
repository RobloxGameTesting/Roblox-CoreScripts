local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local UnifiedEventEnums = require(parent.UnifiedEventEnums)
local UnifiedEventLogEnums = require(AvatarExperienceAnalytics.UnifiedEventLogEnums)

local function getMarketplaceUnifiedItemType(kind: string)
	if kind == "Look" then
		return UnifiedEventLogEnums.MarketplaceUnifiedItemType.LOOK
	elseif kind == "Asset" then
		return UnifiedEventLogEnums.MarketplaceUnifiedItemType.ASSET
	elseif kind == "Bundle" then
		return UnifiedEventLogEnums.MarketplaceUnifiedItemType.BUNDLE
	end
	return nil
end

return getMarketplaceUnifiedItemType