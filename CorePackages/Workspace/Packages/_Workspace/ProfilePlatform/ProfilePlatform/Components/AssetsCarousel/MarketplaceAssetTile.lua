local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local CatalogItemCard = AvatarExperienceCommon.Components.CatalogItemCard.CatalogItemCard
local AvatarExperienceUIKit = require(parent.AvatarExperienceUIKit)
local ItemCardThumbnail = AvatarExperienceUIKit.ItemCardComponents.ItemCardThumbnail

local UserLib = require(parent.UserLib)
local Constants = UserLib.Utils.Constants
local getRbxthumbWithTypeSizeAndOptions = UserLib.Utils.getRbxthumbWithTypeSizeAndOptions

local Enums = require(ProfilePlatform.Common.Enums)
local TextKeys = require(ProfilePlatform.Common.TextKeys)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local FFlagProfilePlatformFixResaleLimitedPrice = require(ProfilePlatform.Flags.FFlagProfilePlatformFixResaleLimitedPrice)

local function MarketplaceAssetTile(props)
	local localization = useLocalization({
		free = TextKeys.CatalogLabelFree,
		offSale = TextKeys.CatalogLabelOffSale,
	})

	local v
	if props.itemType == Enums.ItemTypes.Bundle then
		v = Constants.RbxthumbTypes.BundleThumbnail
	else
		v = Constants.RbxthumbTypes.Asset
	end

	local priceLineContent
	if props.isOffSale then
		if FFlagProfilePlatformFixResaleLimitedPrice and props.lowestResalePrice and props.lowestResalePrice > 0 then
			priceLineContent = { type = Enums.PriceLineContentType.Price, price = props.lowestResalePrice }
		else
			priceLineContent = { type = Enums.PriceLineContentType.Text, text = localization.offSale }
		end
	elseif props.price == 0 then
		priceLineContent = { type = Enums.PriceLineContentType.Text, text = localization.free }
	elseif props.price then
		priceLineContent = { type = Enums.PriceLineContentType.Price, price = props.price }
	end

	return React.createElement(CatalogItemCard, {
		title = props.name,
		presentationSlot = React.createElement(ItemCardThumbnail, {
			url = getRbxthumbWithTypeSizeAndOptions(props.assetId, v, 150),
		}),
		onActivated = props.onActivated,
		priceLineContent = priceLineContent,
		Size = UDim2.fromScale(1, 1),
		Selectable = true,
	})
end

return MarketplaceAssetTile