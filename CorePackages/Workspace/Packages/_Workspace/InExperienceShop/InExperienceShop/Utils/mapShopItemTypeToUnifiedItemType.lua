local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Types = require(InExperienceShop.Types)
local UnifiedEventEnums = require(parent.UnifiedEventEnums)

local function mapShopItemTypeToUnifiedItemType(kind: string)
	local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
	local unifiedEventLogEnums = AvatarExperienceAnalytics.UnifiedEventLogEnums
	local marketplaceUnifiedItemType = unifiedEventLogEnums.MarketplaceUnifiedItemType

	if kind == "GamePass" then
		return marketplaceUnifiedItemType.GAME_PASS
	end

	if kind == "Product" then
		return marketplaceUnifiedItemType.DEVELOPER_PRODUCT
	end

	if kind == "Robux" then
		return marketplaceUnifiedItemType.ROBUX
	end

	return nil
end

return mapShopItemTypeToUnifiedItemType