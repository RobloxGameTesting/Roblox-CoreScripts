local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")

local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local CatalogRowItemCard = AvatarExperienceCommon.Components.CatalogItemCard.CatalogRowItemCard
local AvatarExperienceUIKit = require(parent.AvatarExperienceUIKit)
local ItemCardThumbnail = AvatarExperienceUIKit.ItemCardComponents.ItemCardThumbnail
local tutils = require(parent.tutils)
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local createAXShoppingCartStore = require(AvatarExperienceCatalog.Stores.createAXShoppingCartStore)
local PurchaseItemsErrorStatusMap = require(AvatarExperienceCatalog.Enums.PurchaseItemsErrorStatusMap)
local Constants = require(AvatarExperienceCatalog.Constants)

local useCheckoutRowItemCardViewModel = require(script.Parent.useCheckoutRowItemCardViewModel)

local AvatarExperienceGifting = require(parent.AvatarExperienceGifting)
local AvatarItemGiftEntryPoint = AvatarExperienceGifting.Components.AvatarItemGiftEntryPoint
local useAvatarItemGiftEligibility = AvatarExperienceGifting.Hooks.useAvatarItemGiftEligibility

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXGifting = AvatarExperienceFlags.FFlagAXGifting
local FFlagAXDurablesForMIS = AvatarExperienceFlags.FFlagAXDurablesForMIS
local FFlagAXDurables2Option = AvatarExperienceFlags.FFlagAXDurables2Option
local FFlagAXMISSmallUIChanges = AvatarExperienceFlags.FFlagAXMISSmallUIChanges
local FFlagAXMISWithOffers = AvatarExperienceFlags.FFlagAXMISWithOffers

local AvatarExperienceTimedOptions = require(parent.AvatarExperienceTimedOptions)
local WearTimeSelectedOptionInList = AvatarExperienceTimedOptions.WearTimeSelectedOptionInList
local WearTimeOptionButton = AvatarExperienceTimedOptions.WearTimeOptionButton

local constants = AvatarExperienceCommon.Constants

local ASSET_TYPE_LOCALIZED = Constants.ASSET_TYPE_LOCALIZED
local BUNDLE_TYPE_LOCALIZED = Constants.BUNDLE_TYPE_LOCALIZED
local OFFERS_LOCALIZED = Constants.OFFERS_LOCALIZED

local dict = {
	[tostring(PurchaseItemsErrorStatusMap.SOLD_OUT)] = "Feature.Catalog.Label.Checkout.SoldOut",
	[tostring(PurchaseItemsErrorStatusMap.ALREADY_OWNED)] = "Feature.Catalog.Label.Owned",
	[tostring(PurchaseItemsErrorStatusMap.EXPERIENCE_LINK)] = "Feature.Catalog.Label.Checkout.InExperienceOnly",
	[tostring(PurchaseItemsErrorStatusMap.QUANTITY_LIMIT_EXCEEDED)] = "Feature.Catalog.Label.Checkout.LimitReached",
	[tostring(PurchaseItemsErrorStatusMap.NOT_AVAILABLE_FOR_PURCHASER)] = "Feature.Catalog.Label.Checkout.Unavailable",
	[tostring(PurchaseItemsErrorStatusMap.NOT_FOR_SALE)] = "Feature.Catalog.Label.Checkout.OffSale",
	[tostring(PurchaseItemsErrorStatusMap.PURCHASER_IS_SELLER)] = "Feature.Catalog.Label.Checkout.Unavailable",
	[tostring(PurchaseItemsErrorStatusMap.PURCHASE_PLACE_INVALID)] = "Feature.Catalog.Label.Checkout.InExperienceOnly",
	[tostring(PurchaseItemsErrorStatusMap.PRICE_MISMATCH)] = "Feature.Catalog.Label.Checkout.PriceChanged",
	Unvailable = "Feature.Catalog.Label.Checkout.Unavailable",
}

local function hasAssetTypeLocalizedString(itemType: string, itemSubType: string): boolean -- 1 equivalent call inferred from this helper
	return itemType == Enum.AvatarItemType.Asset.Name and ASSET_TYPE_LOCALIZED[tostring(itemSubType)] ~= nil
end

local function hasBundleTypeLocalizedString(itemType: string, itemSubType: string): boolean -- 1 equivalent call inferred from this helper
	return itemType == Enum.AvatarItemType.Bundle.Name and BUNDLE_TYPE_LOCALIZED[tostring(itemSubType)] ~= nil
end

local function getThumbnailType(itemType: string): string -- 1 equivalent call inferred from this helper
	if itemType == Enum.AvatarItemType.Bundle.Name then
		return "BundleThumbnail"
	end
	return "Asset"
end

local function CheckoutRowItemCard(props)
	local tokens = Foundation.Hooks.useTokens()

	local thumbnailSize = props.thumbnailSize or tokens.Size.Size_2100

	local selectedTimedOptionPrice
	local setSelectedTimedOptionPrice
	local showOfferPillTooltip
	if FFlagAXDurablesForMIS then
		local checkoutRowItemCardViewModel = useCheckoutRowItemCardViewModel(props)
		selectedTimedOptionPrice = checkoutRowItemCardViewModel.selectedTimedOptionPrice
		setSelectedTimedOptionPrice = checkoutRowItemCardViewModel.setSelectedTimedOptionPrice
		showOfferPillTooltip = if FFlagAXDurables2Option then checkoutRowItemCardViewModel.showOfferPillTooltip else nil
	end

	local localization = useLocalization(ASSET_TYPE_LOCALIZED)
	local localization2 = useLocalization(BUNDLE_TYPE_LOCALIZED)
	local localization3 = useLocalization(dict)
	local offersLocalized = useLocalization(OFFERS_LOCALIZED)

	local thumbnailType = getThumbnailType(props.itemType) -- inferred equivalent call

	local itemSubType = React.useMemo(function()
		local itemType = props.itemType
		local itemSubType = props.itemSubType
		if hasAssetTypeLocalizedString(itemType, itemSubType) then -- inferred equivalent call
			return localization[tostring(itemSubType)]
		elseif hasBundleTypeLocalizedString(itemType, itemSubType) then -- inferred equivalent call
			return localization2[tostring(itemSubType)]
		end
		return ""
	end, { localization, localization2, props.itemType, props.itemSubType })

	local priceLineContent = React.useMemo(
		function()
			local list = {}

			if props.status == nil then
				table.insert(list, {
					type = "price",
					price = props.priceInRobux,
					priceInRobuxDiscountedByOffers =
						if FFlagAXMISWithOffers then props.priceInRobuxDiscountedByOffers else nil,
				})

				if
					props.discountInformation
					and (
						not FFlagAXMISWithOffers
						or FFlagAXMISWithOffers
							and props.discountInformation.totalDiscountAmount
							and props.discountInformation.totalDiscountAmount > 0
					)
				then
					table.insert(list, {
						type = "price",
						price = props.discountInformation.originalPrice,
						strikethrough = true,
						isOriginalPrice = true,
						shouldShowOriginalPrice =
							if FFlagAXMISWithOffers then props.priceInRobuxDiscountedByOffers ~= nil else nil,
					})
				end
			elseif props.status == PurchaseItemsErrorStatusMap.PRICE_MISMATCH then
				if props.priceMismatchMetadata then
					table.insert(list, {
						type = "price",
						price = props.priceInRobux,
						priceInRobuxDiscountedByOffers =
							if FFlagAXMISWithOffers then props.priceInRobuxDiscountedByOffers else nil,

						colorStyle = tokens.Color.System.Warning,
					})
					if not FFlagAXMISWithOffers or not props.priceInRobuxDiscountedByOffers then
						table.insert(list, {
							type = "price",
							price = props.priceMismatchMetadata.oldPriceInRobux,
							strikethrough = true,
						})
					end
				else
					table.insert(list, {
						type = "text",
						text = localization3[tostring(PurchaseItemsErrorStatusMap.PRICE_MISMATCH)],
					})
				end
			elseif props.status == PurchaseItemsErrorStatusMap.ALREADY_OWNED then
				table.insert(list, {
					type = "text",
					text = localization3[tostring(PurchaseItemsErrorStatusMap.ALREADY_OWNED)],
				})
			elseif props.status == PurchaseItemsErrorStatusMap.QUANTITY_LIMIT_EXCEEDED then
				table.insert(list, {
					type = "text",
					text = localization3[tostring(PurchaseItemsErrorStatusMap.QUANTITY_LIMIT_EXCEEDED)],
				})
			else
				table.insert(list, {
					type = "text",
					text = if dict[tostring(props.status)]
						then localization3[tostring(props.status)]
						else localization3.Unvailable,
					colorStyle = tokens.Color.System.Warning,
				})
			end
			return list
		end,
		{
			props.priceInRobux,
			props.status,
			props.priceMismatchMetadata,
			localization3,
			tokens,
			props.discountInformation,
			if FFlagAXMISWithOffers then props.priceInRobuxDiscountedByOffers else nil,
		}
	)

	local element
	if FFlagAXDurables2Option then
		local children = React.useMemo(
			function()
				local children = {}
				if props.timedOptions then
					for selectedTimedOptionIndexInReducer, timedOption in props.timedOptions do
						if timedOption.days == 3 or timedOption.days == 0 then
							children[`Option{selectedTimedOptionIndexInReducer}`] = React.createElement(Foundation.View, {
								tag = "fill auto-y padding-top-small",
								LayoutOrder = #props.timedOptions - selectedTimedOptionIndexInReducer + 1,
							}, {
								Button = React.createElement(WearTimeOptionButton, {
									isFullWidth = true,
									option = {
										days = timedOption.days,
										price = timedOption.price,
										discountInformation = timedOption.discountInformation,
										selected = if props.selectedTimedOptionIndexInReducer
											then selectedTimedOptionIndexInReducer == props.selectedTimedOptionIndexInReducer
											else timedOption.selected,
										priceInRobuxDiscountedByOffers = props.priceInRobuxDiscountedByOffers,
									},
									onActivated = function()
										local timedOption = props.timedOptions[selectedTimedOptionIndexInReducer]
										if timedOption then
											if setSelectedTimedOptionPrice then
												setSelectedTimedOptionPrice(timedOption.price)
											end
											if props.onTimedOptionPriceChanged then
												local days
												if timedOption.days ~= 0 then
													days = timedOption.days
												end
												props.onTimedOptionPriceChanged(timedOption.price, days)
											end
										end
									end,
								}),
							})
						end
					end
				end
				return children
			end,
			{
				props.timedOptions,
				props.onTimedOptionPriceChanged,
				props.selectedTimedOptionIndexInReducer,
				setSelectedTimedOptionPrice,
			}
		)

		element = React.createElement(
			Foundation.View,
			{ tag = "row gap-medium align-y-center size-full-0 auto-y", LayoutOrder = 2 },
			children
		)
	end

	local collectibleItemId
	if FFlagAXGifting and props.itemId ~= constants.AVATAR_BLOCKY_DEFAULT_BUNDLE_ID then
		collectibleItemId = props.collectibleItemId
	end

	local areItemsGiftable
	if FFlagAXGifting then
		areItemsGiftable = useAvatarItemGiftEligibility(collectibleItemId).areItemsGiftable
	else
		areItemsGiftable = false
	end

	local element2
	if areItemsGiftable then
		element2 = React.createElement(AvatarItemGiftEntryPoint, {
			collectibleItemId = props.collectibleItemId,
			isCircular = true,
			LayoutOrder = 1,
		})
	end

	return React.createElement(Foundation.View, {
		tag = FFlagAXDurables2Option and "auto-y col size-full-0 gap-xxsmall" or "auto-y row size-full-0 gap-small",

		LayoutOrder = props.LayoutOrder,
		testId = `CheckoutRowItemCard-{props.itemId}`,
	}, {
		RowItemCardContainer = if not FFlagAXDurables2Option
			then React.createElement(Foundation.View, { tag = "auto-xy fill", LayoutOrder = 1 }, {
				CatalogRowItemCard = React.createElement(CatalogRowItemCard, {
					title = props.name,
					presentationSlot = React.createElement(ItemCardThumbnail, {
						url = `rbxthumb://type={thumbnailType}&id={props.itemId}&w=150&h=150`,
					}),
					onActivated = props.onActivated,
					creator = if FFlagAXMISSmallUIChanges
						then nil
						else {
							name = props.creatorName,
							verified = props.creatorVerified,
						},
					priceLineContent = priceLineContent,
					itemType = props.itemRestriction,
					itemSubType = itemSubType,
					timedOptions = if FFlagAXDurablesForMIS then props.timedOptions else nil,
					expirationTime = if FFlagAXDurablesForMIS then props.expirationTime else nil,
					isOwned = if FFlagAXDurablesForMIS then props.isOwned else nil,
					onTimedOptionPriceChanged = if FFlagAXDurablesForMIS then props.onTimedOptionPriceChanged else nil,
					selectedTimedOptionPrice = if FFlagAXDurablesForMIS then selectedTimedOptionPrice else nil,
					setSelectedTimedOptionPrice = if FFlagAXDurablesForMIS then setSelectedTimedOptionPrice else nil,
					selectedTimedOptionIndexInReducer =
						if FFlagAXDurablesForMIS then props.selectedTimedOptionIndexInReducer else nil,

					wearTimeSelectedOptionInList = if FFlagAXDurablesForMIS then WearTimeSelectedOptionInList else nil,
					headerSize = UDim2.fromOffset(thumbnailSize, thumbnailSize),
					footerSize = UDim2.fromScale(0, 1),
					footerAutomaticSize = Enum.AutomaticSize.XY,
					AutomaticSize = Enum.AutomaticSize.XY,
					offersLocalized = offersLocalized,
					offerApplied = props.offerApplied,
				}),
			})
			else nil,

		RightSlot = if not FFlagAXDurables2Option
			then React.createElement(
				Foundation.View,
				{
					tag = if FFlagAXGifting
						then { ["row self-center gap-small anchor-top-right auto-xy"] = true }
						else "auto-xy anchor-top-right self-center",
					LayoutOrder = 2,
				},
				{
					GiftButton = if FFlagAXGifting then element2 else nil,
					RemoveButton = if props.onRemove
						then React.createElement(Foundation.IconButton, {
							icon = "x",
							isCircular = true,
							variant = Foundation.Enums.ButtonVariant.Standard,
							onActivated = props.onRemove,
							LayoutOrder = if FFlagAXGifting then 2 else nil,
						})
						else nil,
				}
			)
			else nil,

		ItemRow = if FFlagAXDurables2Option
			then React.createElement(
				Foundation.View,
				{ tag = "auto-y row size-full-0 gap-small", LayoutOrder = 1 },
				{
					RowItemCardContainer = React.createElement(
						Foundation.View,
						{ tag = "auto-xy fill", LayoutOrder = 1 },
						{
							CatalogRowItemCard = React.createElement(CatalogRowItemCard, {
								title = props.name,
								presentationSlot = React.createElement(ItemCardThumbnail, {
									url = `rbxthumb://type={thumbnailType}&id={props.itemId}&w=150&h=150`,
								}),
								onActivated = props.onActivated,
								onRemove = props.onRemove,
								giftButton = if FFlagAXGifting then element2 else nil,
								hideTimedOptionSelections = true,
								creator = if FFlagAXMISSmallUIChanges
									then nil
									else {
										name = props.creatorName,
										verified = props.creatorVerified,
									},
								priceLineContent = priceLineContent,
								itemStatusInCheckout = props.status,
								itemType = props.itemRestriction,
								itemSubType = itemSubType,
								timedOptions = if FFlagAXDurablesForMIS then props.timedOptions else nil,
								expirationTime = if FFlagAXDurablesForMIS then props.expirationTime else nil,
								isOwned = if FFlagAXDurablesForMIS then props.isOwned else nil,
								onTimedOptionPriceChanged =
									if FFlagAXDurablesForMIS then props.onTimedOptionPriceChanged else nil,

								selectedTimedOptionPrice =
									if FFlagAXDurablesForMIS then selectedTimedOptionPrice else nil,
								setSelectedTimedOptionPrice =
									if FFlagAXDurablesForMIS then setSelectedTimedOptionPrice else nil,

								selectedTimedOptionIndexInReducer =
									if FFlagAXDurablesForMIS then props.selectedTimedOptionIndexInReducer else nil,

								wearTimeSelectedOptionInList =
									if FFlagAXDurablesForMIS then WearTimeSelectedOptionInList else nil,

								headerSize = UDim2.fromOffset(thumbnailSize, thumbnailSize),
								footerSize = UDim2.fromScale(0, 1),
								footerAutomaticSize = Enum.AutomaticSize.XY,
								AutomaticSize = Enum.AutomaticSize.XY,
								offersLocalized = offersLocalized,
								showOfferPillTooltip = showOfferPillTooltip,
								offerApplied = props.offerApplied,
							}),
						}
					),
				}
			)
			else nil,

		OptionsButtonsView =
			if FFlagAXDurables2Option and (not props.isOwned or props.expirationTime ~= nil) then element else nil,

		OptionsButtonsDivider = if FFlagAXDurables2Option
			then React.createElement(
				Foundation.View,
				{ tag = "col size-full-0 auto-y padding-y-medium", LayoutOrder = 3 },
				{
					Divider = React.createElement(Foundation.Divider),
				}
			)
			else nil,
	})
end

return React.memo(CheckoutRowItemCard, tutils.deepEqual)