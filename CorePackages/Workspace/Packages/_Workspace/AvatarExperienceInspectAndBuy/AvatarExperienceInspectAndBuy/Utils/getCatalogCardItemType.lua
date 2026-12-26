local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local AXCommon = require(parent.AXCommon)
local ItemRestrictions = AXCommon.Enums.ItemRestrictions
local CatalogItemCardItemTypeEnum = AXCommon.Components.CatalogItemCard.CatalogItemCardItemTypeEnum

local function getCatalogCardItemType(dict)
	if not dict then
		return nil
	end

	if dict[ItemRestrictions.Limited] then
		return CatalogItemCardItemTypeEnum.Limited
	elseif dict[ItemRestrictions.Collectible] or dict[ItemRestrictions.LimitedUnique] then
		return CatalogItemCardItemTypeEnum.Collectible
	end

	return nil
end

return getCatalogCardItemType