local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum
local Types = require(AvatarExperienceInspectAndBuy.Types)
local convertAssetInfoToItemData = require(AvatarExperienceInspectAndBuy.Utils.convertAssetInfoToItemData)
local convertBundleInfoToItemData = require(AvatarExperienceInspectAndBuy.Utils.convertBundleInfoToItemData)
local getPriceStatus = require(AvatarExperienceInspectAndBuy.Utils.getPriceStatus)
local PriceStatus = require(AvatarExperienceInspectAndBuy.Enums.PriceStatus)
local itemDetailsUtils = require(AvatarExperienceInspectAndBuy.Utils.itemDetailsUtils)
local getPriceInRobux = itemDetailsUtils.getPriceInRobux
local createItemSelectionStore = require(AvatarExperienceInspectAndBuy.Stores.createItemSelectionStore)

local function convertAvatarItemToItemData(item, p) -- 1 equivalent call inferred from this helper
	if item.itemType == ItemTypeEnum.Asset then
		local asset = p.assets[item.id]
		if not asset then
			return nil
		end
		return convertAssetInfoToItemData(asset)
	elseif item.itemType == ItemTypeEnum.Bundle then
		local bundle = p.bundles[item.id]
		if not bundle then
			return nil
		end
		return convertBundleInfoToItemData(bundle)
	end
	return nil
end

local function isPurchasableItem(priceStatus): boolean -- 1 equivalent call inferred from this helper
	return priceStatus == PriceStatus.Free
		or priceStatus == PriceStatus.PurchaseFromRoblox
		or priceStatus == PriceStatus.PurchaseFromResale
end

local function createBulkPurchaseRequestItem(avatarItemToItemData)
	local id = avatarItemToItemData.id and tonumber(avatarItemToItemData.id) or 0
	return {
		id = id,
		itemType = if avatarItemToItemData.itemType == ItemTypeEnum.Asset
			then Enum.AvatarItemType.Asset.Value
			else Enum.AvatarItemType.Bundle.Value,
	}
end

local function getBulkPurchaseEligibleItems(items, p, byId)
	if not items then
		return {
			requestedItems = {},
			totalPrice = 0,
		}
	end

	local requestedItems = {}

	local totalPrice = 0

	for _, item in items do
		local avatarItemToItemData = convertAvatarItemToItemData(item, p) -- inferred equivalent call
		local priceStatus = getPriceStatus(avatarItemToItemData, true)
		if not avatarItemToItemData or not isPurchasableItem(priceStatus) then -- inferred equivalent call
			continue
		end

		local v

		if avatarItemToItemData.id then
			local entry = byId[avatarItemToItemData.id]

			if entry and entry.timedOptions then
				for _, timedOption in entry.timedOptions do
					if timedOption.selected then
						v = getPriceInRobux(avatarItemToItemData, priceStatus)
						local bulkPurchaseRequestItem = createBulkPurchaseRequestItem(avatarItemToItemData)

						if timedOption.days > 0 then
							v = timedOption.price
							bulkPurchaseRequestItem.PurchaseOptions = {
								{
									Type = Enum.PurchaseOption.TimedOption,
									Value = timedOption.days * 86400,
								},
							}
						end
						table.insert(requestedItems, bulkPurchaseRequestItem)
						break
					end
				end
			else
				v = getPriceInRobux(avatarItemToItemData, priceStatus)
				local bulkPurchaseRequestItem = createBulkPurchaseRequestItem(avatarItemToItemData)
				table.insert(requestedItems, bulkPurchaseRequestItem)
			end
		end

		if v ~= nil then
			totalPrice += v
		end
	end

	return {
		requestedItems = requestedItems,
		totalPrice = totalPrice,
	}
end

return {
	convertAvatarItemToItemData = convertAvatarItemToItemData,
	isPurchasableItem = isPurchasableItem,
	createBulkPurchaseRequestItem = createBulkPurchaseRequestItem,
	getBulkPurchaseEligibleItems = getBulkPurchaseEligibleItems,
}