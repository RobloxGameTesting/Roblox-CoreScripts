local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local AXCommon = require(parent.AXCommon)
local Types = require(AvatarExperienceInspectAndBuy.Types)
local PriceStatus = require(AvatarExperienceInspectAndBuy.Enums.PriceStatus)
local getPriceStatus = require(AvatarExperienceInspectAndBuy.Utils.getPriceStatus)
local getPriceLineContent = require(AvatarExperienceInspectAndBuy.Utils.getPriceLineContent)
local itemDetailsUtils = require(AvatarExperienceInspectAndBuy.Utils.itemDetailsUtils)
local getPriceInRobux = itemDetailsUtils.getPriceInRobux
local getPriceStatusInShop = require(AvatarExperienceInspectAndBuy.Utils.getPriceStatusInShop)
local bulkPurchaseUtils = require(AvatarExperienceInspectAndBuy.Utils.bulkPurchaseUtils)
local isPurchasableItem = bulkPurchaseUtils.isPurchasableItem
local FFlagAXIaBEnableShopContext = require(parent.AvatarExperienceFlags).FFlagAXIaBEnableShopContext

local FIntBlackbirdUpsellMinPriceForDiscountInclusive = require(parent.SharedFlags).FIntBlackbirdUpsellMinPriceForDiscountInclusive

local FIntBlackbirdUpsellMaxPriceForDiscountInclusive = require(parent.SharedFlags).FIntBlackbirdUpsellMaxPriceForDiscountInclusive

local v = { isShopContext = true }

local function getDiscount(itemData, p) -- 1 equivalent call inferred from this helper
	if p ~= PriceStatus.PurchaseFromRoblox then
		return nil
	end
	local discountInformation = itemData.discountInformation
	if
		discountInformation
		and discountInformation.totalDiscountAmount
		and discountInformation.totalDiscountAmount > 0
	then
		return discountInformation
	end
	return nil
end

local function isDiscountEligible(discount): boolean -- 1 equivalent call inferred from this helper
	if discount == nil then
		return false
	end

	return discount.originalPrice > FIntBlackbirdUpsellMinPriceForDiscountInclusive
		and (
			FIntBlackbirdUpsellMaxPriceForDiscountInclusive == 0
			or FIntBlackbirdUpsellMaxPriceForDiscountInclusive > discount.originalPrice
		)
end

local function classifyPriceStatus(itemData, p) -- 1 equivalent call inferred from this helper
	if FFlagAXIaBEnableShopContext and p.isShopContext then
		return getPriceStatusInShop(itemData)
	end
	return getPriceStatus(itemData, true)
end

local function getTryOnItemsTotalPrice(items, p)
	local v2 = p or v
	local totalPrice = 0
	local originalPrice = 0
	local itemCount = 0
	local flag = false
	local flag2 = false

	for _, item in items do
		if not item.isEquipped then
			continue
		end

		local result = classifyPriceStatus(item.itemData, v2) -- inferred equivalent call
		if isPurchasableItem(result) then
			local priceInRobux

			if result == PriceStatus.Free then
				priceInRobux = getPriceInRobux(item.itemData, result) or 0
			else
				local priceInRobux2 = getPriceInRobux(item.itemData, result)
				if priceInRobux2 == nil then
					continue
				end
				priceInRobux = priceInRobux2
			end

			local discount = getDiscount(item.itemData, result) -- inferred equivalent call

			totalPrice += priceInRobux

			originalPrice += if discount then discount.originalPrice else priceInRobux
			if isDiscountEligible(discount) then -- inferred equivalent call
				flag = true
			else
				flag2 = true
			end
			itemCount += 1
		end
	end
	return {
		totalPrice = totalPrice,
		originalPrice = originalPrice,
		itemCount = itemCount,
		hasNonDiscountedItems = flag and flag2,
	}
end

return getTryOnItemsTotalPrice