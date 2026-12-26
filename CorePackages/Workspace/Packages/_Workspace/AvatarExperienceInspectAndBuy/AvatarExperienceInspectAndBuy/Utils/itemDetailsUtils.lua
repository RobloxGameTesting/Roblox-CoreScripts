local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local AXCommon = require(parent.AXCommon)
local ItemRestrictions = AXCommon.Enums.ItemRestrictions
local PriceStatus = require(AvatarExperienceInspectAndBuy.Enums.PriceStatus)
local VerifiedBadges = require(parent.VerifiedBadges)
local Constants = require(AvatarExperienceInspectAndBuy.Constants)

local Types = require(AvatarExperienceInspectAndBuy.Types)

local function isCollectible(p): boolean
	if not p then
		return false
	end

	if not p.itemRestrictions then
		return false
	end

	local itemRestriction = p.itemRestrictions[ItemRestrictions.Collectible]
	local itemRestriction2 = p.itemRestrictions[ItemRestrictions.Limited]
	local itemRestriction3 = p.itemRestrictions[ItemRestrictions.LimitedUnique]

	if itemRestriction or itemRestriction2 or itemRestriction3 then
		return true
	end

	return false
end

local function isInExperienceCreationPlayable(p): boolean
	local playabilityStatus = if p then p.playabilityStatus else nil
	if playabilityStatus and Constants.ShowPlayableAttributionMapper[playabilityStatus] then
		return true
	end

	return false
end

local function calculatePurchaseStatusForItem(player, p)
	local lowestResalePrice
	local collectibleLowestAvailableResaleProductId
	local collectibleLowestAvailableResaleItemInstanceId

	if p == PriceStatus.PurchaseFromResale and player.collectibleItemDetails then
		lowestResalePrice = player.collectibleItemDetails.lowestResalePrice

		collectibleLowestAvailableResaleProductId = player.collectibleItemDetails.collectibleLowestAvailableResaleProductId

		collectibleLowestAvailableResaleItemInstanceId = player.collectibleItemDetails.collectibleLowestAvailableResaleItemInstanceId
	end

	return {
		collectibleItemId = player.collectibleItemId,
		collectibleLowestResalePrice = lowestResalePrice,
		collectibleLowestAvailableResaleProductId = collectibleLowestAvailableResaleProductId,
		collectibleLowestAvailableResaleItemInstanceId = collectibleLowestAvailableResaleItemInstanceId,
	}
end

local function isTradeable(p)
	return p
		and p.itemRestrictions
		and (p.itemRestrictions[ItemRestrictions.Limited] or p.itemRestrictions[ItemRestrictions.LimitedUnique])
end

local function getPriceInRobux(p, p2)
	if p and p2 == PriceStatus.PurchaseFromResale and p.collectibleItemDetails then
		return p.collectibleItemDetails.lowestResalePrice
	end
	return if p then p.priceInRobux else nil
end

local function getItemWidth(p: number, p2: number, p3: number): number
	local product = (p2 - 1) * p3
	local rounded = math.floor((p - product) / p2)
	if rounded < 0 then
		return 0
	end
	return rounded
end

local function getCreatorName(p)
	if p and p.creator and p.creator.creatorHasVerifiedBadge and p.creator.creatorName then
		return `{p.creator.creatorName}{VerifiedBadges.emoji.verified}`
	elseif p and p.creator and p.creator.creatorName then
		return p.creator.creatorName
	end
	return ""
end

local function getOriginalPrice(p, p2: string, callback)
	if p and p.isOffSale then
		return p2
	elseif p and p.priceInRobux then
		return callback(p.priceInRobux)
	end
	return ""
end

local function getQuantitySold(p, callback)
	if
		p
		and p.collectibleItemDetails
		and p.collectibleItemDetails.totalQuantity
		and p.collectibleItemDetails.unitsAvailableForConsumption
	then
		return callback(
			p.collectibleItemDetails.totalQuantity - p.collectibleItemDetails.unitsAvailableForConsumption
		) .. "/" .. callback(p.collectibleItemDetails.totalQuantity)
	end
	return ""
end

local function shouldShowPriceLabel(p): boolean
	return p == nil or p == PriceStatus.PurchaseFromResale or p == PriceStatus.PurchaseFromRoblox
end

return {
	isCollectible = isCollectible,
	isInExperienceCreationPlayable = isInExperienceCreationPlayable,
	isTradeable = isTradeable,
	getPriceInRobux = getPriceInRobux,
	getItemWidth = getItemWidth,
	getCreatorName = getCreatorName,
	getOriginalPrice = getOriginalPrice,
	getQuantitySold = getQuantitySold,
	calculatePurchaseStatusForItem = calculatePurchaseStatusForItem,
	shouldShowPriceLabel = shouldShowPriceLabel,
}