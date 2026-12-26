local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent

local Types = require(AvatarExperienceInspectAndBuy.Types)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum
local createItemSelectionStore = require(AvatarExperienceInspectAndBuy.Stores.createItemSelectionStore)
local convertAssetInfoToItemData = require(AvatarExperienceInspectAndBuy.Utils.convertAssetInfoToItemData)
local convertBundleInfoToItemData = require(AvatarExperienceInspectAndBuy.Utils.convertBundleInfoToItemData)
local getPriceStatus = require(AvatarExperienceInspectAndBuy.Utils.getPriceStatus)
local PriceStatus = require(AvatarExperienceInspectAndBuy.Enums.PriceStatus)
local itemDetailsUtils = require(AvatarExperienceInspectAndBuy.Utils.itemDetailsUtils)
local getPriceInRobux = itemDetailsUtils.getPriceInRobux

local function buildBulkPurchaseAnalyticsPayload(data)
	local itemId = data.itemId
	local collectibleResellableInstances = data.collectibleResellableInstances
	local storedData = data.storedData
	local itemSubType, price
	local days

	if data.itemType == ItemTypeEnum.Asset then
		local asset = data.assetsMap and data.assetsMap[itemId]
		if not asset then
			return nil
		end

		local collectibleResellableInstance
		if asset.collectibleItemId and collectibleResellableInstances then
			collectibleResellableInstance = collectibleResellableInstances[asset.collectibleItemId]
		end

		local assetInfoToItemData = convertAssetInfoToItemData(asset, collectibleResellableInstance)
		local priceStatus = getPriceStatus(assetInfoToItemData, true)
		price = getPriceInRobux(assetInfoToItemData, priceStatus)
		itemSubType = asset.assetTypeId

		if storedData and storedData.timedOptions then
			for _, timedOption in storedData.timedOptions do
				if timedOption.selected then
					days = timedOption.days
					price = timedOption.price
					break
				end
			end
		end
	else
		local bundle = data.bundlesMap and data.bundlesMap[itemId]
		if not bundle then
			return nil
		end

		local collectibleResellableInstance
		if bundle.collectibleItemId and collectibleResellableInstances then
			collectibleResellableInstance = collectibleResellableInstances[bundle.collectibleItemId]
		end

		local bundleInfoToItemData = convertBundleInfoToItemData(bundle, collectibleResellableInstance)
		local priceStatus = getPriceStatus(bundleInfoToItemData, true)
		price = getPriceInRobux(bundleInfoToItemData, priceStatus)
		itemSubType = if bundleInfoToItemData then bundleInfoToItemData.itemSubType else nil
	end

	return {
		itemSubType = itemSubType,
		timedOptionDays = days,
		price = price,
	}
end

return buildBulkPurchaseAnalyticsPayload