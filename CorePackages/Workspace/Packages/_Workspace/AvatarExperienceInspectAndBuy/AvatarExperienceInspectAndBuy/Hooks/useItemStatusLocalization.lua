local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local React = require(parent.React)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local Types = require(AvatarExperienceInspectAndBuy.Types)
local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum
local Constants = require(AvatarExperienceInspectAndBuy.Constants)
local AssetLocalizationKeys = Constants.AssetLocalizationKeys
local BundleLocalizationKeys = Constants.BundleLocalizationKeys
local PriceStatusLocalizationKeys = Constants.PriceStatusLocalizationKeys
local ItemDetailsLocalizationKeys = Constants.ItemDetailsLocalizationKeys
local Cryo = require(parent.Cryo)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local function useItemStatusLocalization(p)
	local localizationKeys = React.useMemo(function()
		return if p and p.itemType == ItemTypeEnum.Bundle then BundleLocalizationKeys else AssetLocalizationKeys
	end, { p })

	local result = React.useMemo(function()
		return Cryo.Dictionary.join(localizationKeys, PriceStatusLocalizationKeys, ItemDetailsLocalizationKeys, {
			ownedItems = {
				ItemDetailsLocalizationKeys.ownedItems,
				QUANTITY = if p and p.collectibleItemDetails then p.collectibleItemDetails.resellableCount else 0,
			},
		})
	end, { localizationKeys, p })

	local localization = useLocalization(result)

	return localization
end

return useItemStatusLocalization