local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local Enums = require(ProfilePlatform.Common.Enums)
local UserLib = require(parent.UserLib)
local AvatarExperienceInspectAndBuy = require(parent.AvatarExperienceInspectAndBuy)
local Constants = AvatarExperienceInspectAndBuy.Constants
local getPriceStatusInShop = AvatarExperienceInspectAndBuy.Utils.getPriceStatusInShop
local PriceStatus = AvatarExperienceInspectAndBuy.Enums.PriceStatus

local constants = UserLib.Utils.Constants
local getRbxthumbWithTypeSizeAndOptions = UserLib.Utils.getRbxthumbWithTypeSizeAndOptions

local Types = require(ProfilePlatform.Common.Types)

local Asset = constants.RbxthumbTypes.Asset
local BundleThumbnail = constants.RbxthumbTypes.BundleThumbnail

local dict = {
	Shirt = "Classic Shirt",
	Pants = "Classic Pants",
	TShirt = "Classic T-Shirt",
	TShirtAccessory = "T-Shirt",
	DressSkirtAccessory = "Dresses & Skirts",
}

local function isPurchasableStatus(priceStatusInShop: string): boolean -- 1 equivalent call inferred from this helper
	return priceStatusInShop == PriceStatus.Free
		or priceStatusInShop == PriceStatus.PurchaseFromRoblox
		or priceStatusInShop == PriceStatus.PurchaseFromResale
end

local function isBundle(p): boolean -- 1 equivalent call inferred from this helper
	return p.itemType == Enums.ItemTypes.Bundle or p.itemType == "Bundle"
end

local function getThumbnailUrl(p)
	local v = if isBundle(p) then BundleThumbnail else Asset -- inferred equivalent call
	return getRbxthumbWithTypeSizeAndOptions(p.id, v, 150)
end

local function getAssetTypeDisplayName(itemSubType: string?, assetTypeNames)
	if not itemSubType then
		return ""
	end

	if assetTypeNames and assetTypeNames[itemSubType] then
		return assetTypeNames[itemSubType]
	end

	local number = tonumber(itemSubType)
	if not number then
		return dict[itemSubType] or itemSubType
	end

	for _, enumItem in Enum.AvatarAssetType:GetEnumItems() do
		if enumItem.Value == number then
			return dict[enumItem.Name] or enumItem.Name:gsub("(%l)(%u)", "%1 %2")
		end
	end
	return ""
end

local function getItemTypeDisplayName(data, p)
	if data.taxonomyName then
		return data.taxonomyName
	end

	local assetTypeNames = p.assetTypeNames

	local isBundle2 = data.itemType == Enums.ItemTypes.Bundle or data.itemType == "Bundle"
	if isBundle2 then
		if data.itemSubType and assetTypeNames and assetTypeNames[data.itemSubType] then
			return assetTypeNames[data.itemSubType]
		end
		return if p and p.bundle then p.bundle else "Bundle"
	end
	return getAssetTypeDisplayName(data.itemSubType, assetTypeNames)
end

local function shouldShowBundleParts(p): boolean
	local priceStatusInShop = getPriceStatusInShop(p)
	if p.isOwned or not isPurchasableStatus(priceStatusInShop) then -- inferred equivalent call
		return false
	end
	return p.bundlePartsCount ~= nil and p.bundlePartsCount > 0
end

return {
	isPurchasableStatus = isPurchasableStatus,
	getPriceStatus = function(p)
		return getPriceStatusInShop(p)
	end,
	PriceStatusEnum = PriceStatus,
	getThumbnailUrl = getThumbnailUrl,
	getItemTypeDisplayName = getItemTypeDisplayName,
	shouldShowBundleParts = shouldShowBundleParts,
	ASSET_TYPE_LOCALIZATION_KEYS = Constants.AssetLocalizationKeys,
	BUNDLE_TYPE_LOCALIZATION_KEYS = Constants.BundleLocalizationKeys,
	PRICE_STATUS_LOCALIZATION_KEYS = Constants.PriceStatusLocalizationKeys,
}