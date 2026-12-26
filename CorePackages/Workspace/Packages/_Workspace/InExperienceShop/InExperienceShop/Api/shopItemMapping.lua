local InExperienceShop = script:FindFirstAncestor("InExperienceShop")

local Types = require(InExperienceShop.Types)
local formatUpdatedDate = require(InExperienceShop.Utils.formatUpdatedDate)

local function makeRequestKey(p: number, p2): string
	return tostring(p) .. ":" .. tostring(p2)
end

local function toShopItemThumbnail(iconImageAssetId): string -- 1 equivalent call inferred from this helper
	if iconImageAssetId == nil then
		return ""
	end
	return "rbxassetid://" .. tostring(iconImageAssetId)
end

local function toShopItemCreator(creator) -- 1 equivalent call inferred from this helper
	if creator == nil then
		return nil
	end
	return {
		name = creator.Name,
		hasVerifiedBadge = creator.HasVerifiedBadge == true,
	}
end

local function toShopItemName(data) -- 1 equivalent call inferred from this helper
	return data.DisplayName or data.Name
end

local function toShopItem(data, itemType, p: number)
	local id = if itemType == "Product" then tostring(data.ProductId) else tostring(p)

	return {
		id = id,
		name = toShopItemName(data), -- inferred equivalent call
		thumbnail = toShopItemThumbnail(data.IconImageAssetId), -- inferred equivalent call
		price = data.PriceInRobux,
		userBasePriceInRobux = data.UserBasePriceInRobux or data.BasePriceInRobux,
		description = data.Description,
		updated = formatUpdatedDate(data.Updated),
		isOwned = false,
		itemType = itemType,
		creator = toShopItemCreator(data.Creator), -- inferred equivalent call
	}
end

return {
	makeRequestKey = makeRequestKey,
	toShopItemThumbnail = toShopItemThumbnail,
	toShopItemCreator = toShopItemCreator,
	toShopItem = toShopItem,
}