local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local Types = require(AvatarExperienceInspectAndBuy.Types)
local AvatarExperienceModel = require(AvatarExperienceInspectAndBuy.Parent.AvatarExperienceModel)
local React = require(parent.React)
local useMemo = React.useMemo
local useCallback = React.useCallback
local RoactUtils = require(parent.RoactUtils)
local convertAssetInfoToItemData = require(AvatarExperienceInspectAndBuy.Utils.convertAssetInfoToItemData)
local convertBundleInfoToItemData = require(AvatarExperienceInspectAndBuy.Utils.convertBundleInfoToItemData)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local tutils = require(parent.tutils)
local PerformFetch = require(parent.Http).PerformFetch
local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXEnableBatchItemDetailsFetchV2 = AvatarExperienceFlags.FFlagAXEnableBatchItemDetailsFetchV2
local Constants = require(AvatarExperienceInspectAndBuy.Constants)
local BatchItemDetailsPerformFetchKey = Constants.BatchItemDetailsPerformFetchKey

local function getResellableInsances(p)
	return p.collectibleResellableInstances
end

local function useConvertedItemData(p)
	local id = if p then p.id else nil
	local itemType = if p then p.itemType else nil

	local callback = useCallback(function(p)
		if itemType == ItemTypeEnum.Asset then
			return p.assets[id]
		elseif itemType == ItemTypeEnum.Bundle then
			return p.bundles[id]
		end
		return nil
	end, { id, itemType })

	local callback2 = useCallback(function(p)
		if FFlagAXEnableBatchItemDetailsFetchV2 then
			return PerformFetch.GetStatus(p, BatchItemDetailsPerformFetchKey)
		elseif id and itemType then
			local text = string.format(
				"inspectAndBuy.%d.getItemDetails.%s.%s",
				p.storeId,
				id,
				if itemType == ItemTypeEnum.Asset then tostring(Enum.AvatarItemType.Asset) else tostring(Enum.AvatarItemType.Bundle)
			)
			return PerformFetch.GetStatus(p, text)
		end
		return nil
	end, { id, itemType })

	local result = useSelector(callback, tutils.deepEqual)
	local result2 = useSelector(getResellableInsances, tutils.deepEqual)
	local result3 = useSelector(callback2, tutils.deepEqual)

	local result4 = useMemo(function()
		local entry
		if result and result.collectibleItemId ~= nil and result2 ~= nil then
			entry = result2[result.collectibleItemId]
		end

		if result then
			if itemType == ItemTypeEnum.Asset then
				return (convertAssetInfoToItemData(result, entry))
			elseif itemType == ItemTypeEnum.Bundle then
				return (convertBundleInfoToItemData(result, entry))
			end
		end

		return nil
	end, { result, result2, itemType })

	return result4, result3
end

return useConvertedItemData