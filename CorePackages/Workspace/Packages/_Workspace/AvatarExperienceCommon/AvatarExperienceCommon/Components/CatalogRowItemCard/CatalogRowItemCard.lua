local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local useTokens = Foundation.Hooks.useTokens
local AvatarExperienceUIKit = require(parent.AvatarExperienceUIKit)
local ItemCardComponents = AvatarExperienceUIKit.ItemCardComponents
local ItemCardHeader = ItemCardComponents.ItemCardHeader
local ItemCardBadge = ItemCardComponents.ItemCardBadge
local ItemCardStatus = ItemCardComponents.ItemCardStatus
local ItemCardHeaderCornersOverlay = ItemCardComponents.ItemCardHeaderCornersOverlay
local ItemCardIcon = ItemCardComponents.ItemCardIcon

local IndicatorStack = require(AvatarExperienceCommon.Components.IndicatorStack.IndicatorStack)
local shouldRenderIndicatorStack = require(AvatarExperienceCommon.Utils.shouldRenderIndicatorStack)
local LicensingBadge = require(AvatarExperienceCommon.Components.LicensingBadge.LicensingBadge)
local CatalogRowItemCardFooter = require(script.Parent.CatalogRowItemCardFooter)
local CatalogItemCardItemTypeEnum = require(script.Parent.Parent.CatalogItemCard.Enums.CatalogItemCardItemTypeEnum)
local CatalogItemCardItemInfoEnum = require(script.Parent.Parent.CatalogItemCard.Enums.CatalogItemCardItemInfoEnum)

local CatalogItemCardStatusIconTypeEnum = require(script.Parent.Parent.CatalogItemCard.Enums.CatalogItemCardStatusIconTypeEnum)
local CatalogItemCardBadgeMaps = require(script.Parent.Parent.CatalogItemCard.CatalogItemCardBadgeMaps)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXDurablesForMIS = AvatarExperienceFlags.FFlagAXDurablesForMIS
local FFlagAXDurables2Option = AvatarExperienceFlags.FFlagAXDurables2Option
local FFlagAXIaBPlusExclusiveUpsell = AvatarExperienceFlags.FFlagAXIaBPlusExclusiveUpsell
local FFlagAXMarketplaceItemCardIndicatorStack = AvatarExperienceFlags.FFlagAXMarketplaceItemCardIndicatorStack
local FFlagAXMarketplaceLicensingItemCards = AvatarExperienceFlags.FFlagAXMarketplaceLicensingItemCards
local FFlagAXGifting = AvatarExperienceFlags.FFlagAXGifting

local AvatarExperienceModel = require(parent.AvatarExperienceModel)

local TimedOptionType = require(AvatarExperienceCommon.Types.TimedOptionType)

local FFlagAXEnableTimedOptionsForCatalogRowCard = AvatarExperienceFlags.FFlagAXEnableTimedOptionsForCatalogRowCard
local FFlagAXRemoveDynamicHeadBadge = AvatarExperienceFlags.FFlagAXRemoveDynamicHeadBadge

local itemTypeToContentMap = CatalogItemCardBadgeMaps.itemTypeToContentMap
local itemInfoIconMap = CatalogItemCardBadgeMaps.itemInfoIconMap

local itemStatusIconTypeToIconMap = if FFlagAXMarketplaceItemCardIndicatorStack
	then CatalogItemCardBadgeMaps.itemStatusIconTypeToIconMap
	else CatalogItemCardBadgeMaps.rowItemStatusIconTypeToIconMap

local function buildItemStatusContent(itemStatus, icon: string?)
	if itemStatus.type == "text" then
		return { type = "text", text = itemStatus.text }
	elseif itemStatus.type == "badge" then
		return {
			type = "badge",
			content = {
				{ type = "icon", icon = icon },
				{ type = "text", text = itemStatus.text },
			},
		}
	end
	if icon then
		return { type = "icon", icon = icon }
	end

	return nil
end

local forwardRef = React.forwardRef(function(props, ref)
	local tokens = useTokens()
	local icon = if props.itemInfo then itemInfoIconMap[props.itemInfo] else nil

	local itemTypeToContent = if props.itemType then itemTypeToContentMap[props.itemType] else nil

	local icon2
	if
		props.itemStatus
		and props.itemStatus.type ~= "text"
		and (
			props.itemStatus.type == "icon"
			or FFlagAXMarketplaceItemCardIndicatorStack and props.itemStatus.type == "badge"
		)
	then
		icon2 = itemStatusIconTypeToIconMap[props.itemStatus.iconType]
	end

	local topLeftSlot
	if FFlagAXMarketplaceLicensingItemCards and props.itemLicensingInfo then
		topLeftSlot = React.createElement(LicensingBadge, {
			itemLicensingInfo = props.itemLicensingInfo,
			isInteractive = false,
			passiveSize = Foundation.Enums.BadgeSize.XSmall,
		})
	end

	local bottomRightSlot
	if FFlagAXMarketplaceItemCardIndicatorStack then
		local itemStatusContent = if props.itemStatus then buildItemStatusContent(props.itemStatus, icon2) else nil
		if shouldRenderIndicatorStack(itemStatusContent, itemTypeToContent) then
			bottomRightSlot = React.createElement(IndicatorStack, {
				statusContent = itemStatusContent,
				itemTypeContent = itemTypeToContent,
			})
		else
			bottomRightSlot = nil
		end
	end
	return React.createElement("TextButton", {
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		[React.Event.Activated] = if props.isDisabled then nil else props.onActivated,
		ref = ref,
		AutomaticSize = props.AutomaticSize,
		LayoutOrder = props.LayoutOrder,
		SelectionGroup = true,
		ClipsDescendants = false,
		[React.Tag] = props.tag,
	}, {
		HorizontalLayout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			Padding = UDim.new(0, tokens.Gap.Medium),
		}),

		Header = React.createElement(
			ItemCardHeader,
			{
				LayoutOrder = 1,
				aspectRatio = props.headerAspectRatio,
				Size = props.headerSize,
				overlaySlot = if FFlagAXMarketplaceItemCardIndicatorStack
					then React.createElement(ItemCardHeaderCornersOverlay, {
						topLeftSlot = topLeftSlot,
						bottomRightSlot = bottomRightSlot,
						constrainTopLeftSlot = topLeftSlot ~= nil,
					})
					else React.createElement(ItemCardHeaderCornersOverlay, {
						topLeftSlot = if props.itemStatus and props.itemStatus.type == "badge"
							then React.createElement(ItemCardBadge, {
								content = {
									{ type = "icon", icon = itemStatusIconTypeToIconMap[props.itemStatus.iconType] },
									{ type = "text", text = props.itemStatus.text },
								},
							})
							elseif props.itemStatus
							then (if props.itemStatus.type == "text" then React.createElement(ItemCardStatus, {
								text = props.itemStatus.text,
							}) elseif icon2 then React.createElement(ItemCardIcon, { icon = icon2 }) else nil)
							else nil,

						bottomLeftSlot = if itemTypeToContent
							then React.createElement(ItemCardBadge, { content = itemTypeToContent })
							else nil,

						bottomRightSlot = if FFlagAXRemoveDynamicHeadBadge then nil
							elseif icon
							then React.createElement(ItemCardBadge, { content = { { type = "icon", icon = icon } } })
							else nil,
					}),
			},
			props.presentationSlot
		),

		Footer = React.createElement(CatalogRowItemCardFooter, {
			title = props.title,
			creatorName = if props.creator then props.creator.name else nil,
			bundlePartsText = props.bundlePartsText,
			itemSubType = props.itemSubType,
			creatorHasVerifiedBadge = if props.creator then props.creator.verified else nil,
			priceLineContent = props.priceLineContent,
			itemStatusInCheckout = if FFlagAXDurables2Option then props.itemStatusInCheckout else nil,
			expirationTime = if FFlagAXDurablesForMIS or FFlagAXEnableTimedOptionsForCatalogRowCard
				then props.expirationTime
				else nil,

			isOwned = if FFlagAXDurablesForMIS or FFlagAXEnableTimedOptionsForCatalogRowCard then props.isOwned else nil,

			timedOptions =
				if FFlagAXDurablesForMIS or FFlagAXEnableTimedOptionsForCatalogRowCard then props.timedOptions else nil,

			onTimedOptionPriceChanged = if FFlagAXDurablesForMIS or FFlagAXEnableTimedOptionsForCatalogRowCard
				then props.onTimedOptionPriceChanged
				else nil,

			selectedTimedOptionPrice = if FFlagAXDurablesForMIS or FFlagAXEnableTimedOptionsForCatalogRowCard
				then props.selectedTimedOptionPrice
				else nil,

			setSelectedTimedOptionPrice = if FFlagAXDurablesForMIS or FFlagAXEnableTimedOptionsForCatalogRowCard
				then props.setSelectedTimedOptionPrice
				else nil,

			selectedTimedOptionIndexInReducer = if FFlagAXDurablesForMIS or FFlagAXEnableTimedOptionsForCatalogRowCard
				then props.selectedTimedOptionIndexInReducer
				else nil,

			wearTimeSelectedOptionInList = if FFlagAXDurablesForMIS or FFlagAXEnableTimedOptionsForCatalogRowCard
				then props.wearTimeSelectedOptionInList
				else nil,

			onRemove = if FFlagAXDurables2Option then props.onRemove else nil,
			giftButton = if FFlagAXGifting then props.giftButton else nil,
			actionButton = if FFlagAXIaBPlusExclusiveUpsell then props.actionButton else nil,
			hideTimedOptionSelections = if FFlagAXDurables2Option then props.hideTimedOptionSelections else nil,
			LayoutOrder = 2,
			Size = props.footerSize,
			AutomaticSize = if props.footerAutomaticSize then props.footerAutomaticSize else Enum.AutomaticSize.Y,
			offersLocalized = props.offersLocalized,
			offerApplied = props.offerApplied,
			showOfferPillTooltip = if FFlagAXDurables2Option then props.showOfferPillTooltip else nil,
		}),
	})
end)

return forwardRef