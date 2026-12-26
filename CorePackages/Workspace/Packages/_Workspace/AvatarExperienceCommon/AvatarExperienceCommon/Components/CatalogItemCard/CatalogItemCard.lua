local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent
local React = require(parent.React)
local AvatarExperienceUIKit = require(parent.AvatarExperienceUIKit)
local Responsive = require(parent.Responsive)

local ItemCardComponents = AvatarExperienceUIKit.ItemCardComponents
local ItemCardFooter = ItemCardComponents.ItemCardFooter
local ItemCardHeader = ItemCardComponents.ItemCardHeader
local ItemCard = ItemCardComponents.ItemCard
local ItemCardBadge = ItemCardComponents.ItemCardBadge
local ItemCardStatus = ItemCardComponents.ItemCardStatus
local ItemCardHeaderCornersOverlay = ItemCardComponents.ItemCardHeaderCornersOverlay
local ItemCardPriceLine = ItemCardComponents.ItemCardPriceLine
local ItemCardIcon = ItemCardComponents.ItemCardIcon
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local BadgeSize = Foundation.Enums.BadgeSize
local IconSize = Foundation.Enums.IconSize
local Icon = Foundation.Icon

local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local IndicatorStack = require(AvatarExperienceCommon.Components.IndicatorStack.IndicatorStack)
local shouldRenderIndicatorStack = require(AvatarExperienceCommon.Utils.shouldRenderIndicatorStack)
local LicensingBadge = require(AvatarExperienceCommon.Components.LicensingBadge.LicensingBadge)
local CatalogItemCardItemTypeEnum = require(script.Parent.Enums.CatalogItemCardItemTypeEnum)
local CatalogItemCardItemInfoEnum = require(script.Parent.Enums.CatalogItemCardItemInfoEnum)
local CatalogItemCardStatusIconTypeEnum = require(script.Parent.Enums.CatalogItemCardStatusIconTypeEnum)
local ItemStatusTypeEnum = require(script.Parent.Enums.ItemStatusTypeEnum)
local CatalogItemCardBadgeMaps = require(script.Parent.CatalogItemCardBadgeMaps)

local CatalogItemCardSelectedOverlay = require(script.Parent.CatalogItemCardSelectedOverlay)
local useSelectedOverlayButton = require(script.Parent.useSelectedOverlayButton)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXInventoryDurablesSupport = AvatarExperienceFlags.FFlagAXInventoryDurablesSupport
local FFlagAXModeratedItemIconUpdates = AvatarExperienceFlags.FFlagAXModeratedItemIconUpdates
local FFlagAXShowFaeUpsell = AvatarExperienceFlags.FFlagAXShowFaeUpsell
local FFlagAXFixBadgeStatusConfigOptions = AvatarExperienceFlags.FFlagAXFixBadgeStatusConfigOptions
local FFlagAXRemoveDynamicHeadBadge = AvatarExperienceFlags.FFlagAXRemoveDynamicHeadBadge
local FFlagAXMarketplaceItemCardIndicatorStack = AvatarExperienceFlags.FFlagAXMarketplaceItemCardIndicatorStack
local FFlagAXMarketplaceLicensingItemCards = AvatarExperienceFlags.FFlagAXMarketplaceLicensingItemCards
local FFlagAXEnableInventorySearch = AvatarExperienceFlags.FFlagAXEnableInventorySearch

local AvatarExperienceModel = require(parent.AvatarExperienceModel)

local DURABLE_ICON = CatalogItemCardBadgeMaps.DURABLE_ICON
local FAE_ICON = CatalogItemCardBadgeMaps.FAE_ICON

local itemTypeToContentMap = CatalogItemCardBadgeMaps.itemTypeToContentMap
local itemInfoIconMap = CatalogItemCardBadgeMaps.itemInfoIconMap
local itemStatusIconTypeToIconMap = CatalogItemCardBadgeMaps.itemStatusIconTypeToIconMap

local function selectIsPortrait(p): boolean
	return p.DeviceOrientation == Responsive.Keys.Portrait
end

local function buildBadgeStatusContent(icon: string?, text: string?)
	local badgeStatusContent = {
		{ type = "icon", icon = icon },
	}
	if text then
		table.insert(badgeStatusContent, { type = "text", text = text })
	end
	return badgeStatusContent
end

local function buildItemStatusContent(itemStatus, icon: string?, text: string?, isSelected: boolean?)
	if itemStatus then
		local badgeStatusContent
		if itemStatus.type == ItemStatusTypeEnum.Badge then
			badgeStatusContent = if FFlagAXFixBadgeStatusConfigOptions or FFlagAXShowFaeUpsell
				then buildBadgeStatusContent(icon, itemStatus.text)
				else {
					{ type = "icon", icon = icon },
					{ type = "text", text = itemStatus.text },
				}
		end

		if itemStatus.type == ItemStatusTypeEnum.Text and itemStatus.text then
			return { type = "text", text = itemStatus.text }
		elseif itemStatus.type == ItemStatusTypeEnum.Badge and badgeStatusContent then
			return { type = "badge", content = badgeStatusContent, displayBorder = true }
		elseif icon then
			return { type = "icon", icon = icon }
		end

		if not isSelected or itemStatus.iconType == CatalogItemCardStatusIconTypeEnum.Moderated then
			return nil
		end
	end

	if FFlagAXInventoryDurablesSupport and text then
		return {
			type = "badge",
			content = {
				{ type = "icon", icon = DURABLE_ICON },
				{ type = "text", text = text },
			},
			displayBorder = true,
		}
	end

	return nil
end

local function buildSelectedOverlayBadge(itemStatus, icon: string?, text: string?)
	local iconType = itemStatus and itemStatus.iconType
	local itemStatusText = itemStatus and itemStatus.text

	if FFlagAXShowFaeUpsell and iconType == CatalogItemCardStatusIconTypeEnum.FAE then
		return { icon = FAE_ICON }
	end
	if icon and itemStatusText then
		return { icon = icon, text = itemStatusText }
	end

	if FFlagAXInventoryDurablesSupport and text and iconType ~= CatalogItemCardStatusIconTypeEnum.Moderated then
		return { icon = DURABLE_ICON, text = text }
	end
	return nil
end

local function SelectedIndicatorCorners(props)
	local selectedOverlayButton = useSelectedOverlayButton(props.hasOverlayButton)

	return React.createElement(ItemCardHeaderCornersOverlay, {
		topLeftSlot = if FFlagAXMarketplaceLicensingItemCards then props.topLeftSlot else nil,
		bottomRightSlot = props.bottomRightSlot,
		bottomInset = if selectedOverlayButton.isVisible then selectedOverlayButton.occupiedHeight else nil,
		constrainTopLeftSlot = FFlagAXMarketplaceLicensingItemCards and props.topLeftSlot ~= nil,
	})
end

local forwardRef = React.forwardRef(function(props, p)
	local tokens = if FFlagAXModeratedItemIconUpdates or FFlagAXMarketplaceLicensingItemCards then useTokens() else nil

	local v = false
	local ref = p
	local onAbsoluteSizeChanged
	if FFlagAXMarketplaceLicensingItemCards then
		local size_3000 = tokens.Size.Size_3000
		local state, setState = React.useState(false)
		v = state
		local ref2 = React.useRef(state)
		local ref3 = React.useRef(nil)
		ref = ref3
		React.useImperativeHandle(p, function()
			return ref3.current
		end, {})
		local callback = React.useCallback(function(guiObject)
			local x = guiObject.AbsoluteSize.X
			if x == 0 then
				return
			end

			local current = x <= size_3000
			if current ~= ref2.current then
				ref2.current = current
				setState(current)
			end
		end, { size_3000 })
		onAbsoluteSizeChanged = callback
		React.useLayoutEffect(function()
			if ref3.current then
				callback(ref3.current)
			end
		end, { callback })
	end
	local title = props.title or props.creator or props.priceLineContent
	local icon = if props.itemInfo then itemInfoIconMap[props.itemInfo] else nil
	local itemTypeToContent = if props.itemType then itemTypeToContentMap[props.itemType] else nil

	local v2 = if FFlagAXModeratedItemIconUpdates then useSelector(selectIsPortrait) else nil

	local itemStatusIconTypeToIcon
	if
		props.itemStatus
		and (props.itemStatus.type == ItemStatusTypeEnum.Icon or props.itemStatus.type == ItemStatusTypeEnum.Badge)
		and props.itemStatus.iconType
	then
		itemStatusIconTypeToIcon = itemStatusIconTypeToIconMap[props.itemStatus.iconType]
	end

	local backgroundLayers = props.backgroundLayers

	local suppressBorder = backgroundLayers ~= nil and #backgroundLayers > 0

	local topLeftSlot
	if FFlagAXMarketplaceLicensingItemCards and props.itemLicensingInfo then
		topLeftSlot = React.createElement(LicensingBadge, {
			itemLicensingInfo = props.itemLicensingInfo,
			isInteractive = false,
			passiveSize = if v then BadgeSize.XSmall else BadgeSize.Small,
		})
	end

	local bottomRightSlot
	if FFlagAXMarketplaceItemCardIndicatorStack then
		local itemStatusContent = buildItemStatusContent(
			props.itemStatus,
			itemStatusIconTypeToIcon,
			props.expirationTime,
			props.isSelected
		)
		if shouldRenderIndicatorStack(itemStatusContent, itemTypeToContent) then
			bottomRightSlot = React.createElement(IndicatorStack, {
				statusContent = itemStatusContent,
				itemTypeContent = itemTypeToContent,
			})
		else
			bottomRightSlot = nil
		end
	end
	local function renderPresentationSlot()
		if props.itemStatus and props.itemStatus.type == ItemStatusTypeEnum.Placeholder then
			if not props.itemStatus.iconType then
				return nil
			end

			return React.createElement(
				Foundation.View,
				{ tag = "size-full clip radius-medium row align-x-center align-y-center" },
				{
					icon = if FFlagAXModeratedItemIconUpdates
						then React.createElement(Icon, {
							name = itemStatusIconTypeToIconMap[props.itemStatus.iconType],
							style = tokens.Color.Content.Muted,
							size = if v2 then IconSize.Large else 40,
						})
						else React.createElement(Foundation.Image, {
							Image = itemStatusIconTypeToIconMap[props.itemStatus.iconType],
							Size = UDim2.fromScale(0.33, 0.33),
						}),
				}
			)
		end

		return props.presentationSlot
	end

	local createElement = React.createElement
	local onActivated = props.onActivated
	local isDisabled = props.isDisabled

	local size = props.Size
	local automaticSize = props.AutomaticSize
	local layoutOrder = props.LayoutOrder
	local tag = props.tag
	local selectable = props.Selectable
	local isSelected = props.isSelected

	local imageScaleType = props.imageScaleType

	local reactCreateElement = React.createElement
	local headerAspectRatio = props.headerAspectRatio
	local overlaySlot

	if FFlagAXMarketplaceItemCardIndicatorStack then
		overlaySlot = React.createElement(React.Fragment, nil, {
			CatalogItemCardCorners = if props.isSelected and bottomRightSlot
				then React.createElement(SelectedIndicatorCorners, {
					topLeftSlot = topLeftSlot,
					bottomRightSlot = bottomRightSlot,
					hasOverlayButton = props.onOverlayButtonActivated ~= nil and props.overlayButtonText ~= nil,
				})
				else React.createElement(ItemCardHeaderCornersOverlay, {
					topLeftSlot = topLeftSlot,
					bottomRightSlot = bottomRightSlot,
					constrainTopLeftSlot = topLeftSlot ~= nil,
				}),
			CatalogItemCardSelection = if props.isSelected
				then React.createElement(
					CatalogItemCardSelectedOverlay,
					if props.onOverlayButtonActivated and props.overlayButtonText then {
						onActivated = props.onOverlayButtonActivated,
						buttonText = props.overlayButtonText,
						suppressBorder = suppressBorder,
					} elseif suppressBorder then { suppressBorder = true } else nil
				)
				else nil,
		})
	elseif props.isSelected then
		local createElement2 = React.createElement
		local props2

		if props.onOverlayButtonActivated and props.overlayButtonText then
			props2 = {
				onActivated = props.onOverlayButtonActivated,
				buttonText = props.overlayButtonText,
				suppressBorder = suppressBorder,
				badge = if FFlagAXFixBadgeStatusConfigOptions
					then buildSelectedOverlayBadge(props.itemStatus, itemStatusIconTypeToIcon, props.expirationTime)
					elseif FFlagAXShowFaeUpsell and props.itemStatus and props.itemStatus.iconType == CatalogItemCardStatusIconTypeEnum.FAE
					then { icon = FAE_ICON }
					elseif itemStatusIconTypeToIcon and props.itemStatus and props.itemStatus.text then {
						icon = itemStatusIconTypeToIcon,
						text = props.itemStatus.text,
					}
					elseif FFlagAXInventoryDurablesSupport and props.expirationTime and (not props.itemStatus or props.itemStatus.iconType ~= CatalogItemCardStatusIconTypeEnum.Moderated)
					then {
						icon = DURABLE_ICON,
						text = props.expirationTime,
					}
					else nil,
			}
		elseif FFlagAXInventoryDurablesSupport and itemStatusIconTypeToIcon then
			props2 = {
				itemStatusIcon = itemStatusIconTypeToIcon,
				suppressBorder = suppressBorder,
			}
		elseif suppressBorder then
			props2 = { suppressBorder = true }
		else
			props2 = nil
		end

		overlaySlot = createElement2(CatalogItemCardSelectedOverlay, props2)
	else
		overlaySlot = React.createElement(ItemCardHeaderCornersOverlay, {
			topLeftSlot = if props.itemStatus
				then (if props.itemStatus.type == ItemStatusTypeEnum.Text and props.itemStatus.text then React.createElement(ItemCardStatus, {
					text = props.itemStatus.text,
				}) elseif props.itemStatus.type == ItemStatusTypeEnum.Badge then React.createElement(ItemCardBadge, {
					content = if FFlagAXFixBadgeStatusConfigOptions or FFlagAXShowFaeUpsell
						then buildBadgeStatusContent(itemStatusIconTypeToIcon, props.itemStatus.text)
						else {
							{ type = "icon", icon = itemStatusIconTypeToIcon },
							{ type = "text", text = props.itemStatus.text },
						},
					displayBorder = true,
				}) elseif itemStatusIconTypeToIcon then React.createElement(ItemCardIcon, {
					icon = itemStatusIconTypeToIcon,
				}) else nil)
				elseif FFlagAXInventoryDurablesSupport and props.expirationTime
				then React.createElement(ItemCardBadge, {
					content = {
						{ type = "icon", icon = DURABLE_ICON },
						{ type = "text", text = props.expirationTime },
					},
					displayBorder = true,
				})
				elseif itemTypeToContent then React.createElement(ItemCardBadge, {
					content = itemTypeToContent,
				})
				else nil,

			bottomRightSlot = if FFlagAXRemoveDynamicHeadBadge then nil
				elseif icon then React.createElement(ItemCardBadge, { content = { { type = "icon", icon = icon } } })
				else nil,
		})
	end

	local props2 = {
		aspectRatio = headerAspectRatio,
		overlaySlot = overlaySlot,
		BackgroundTransparency = if backgroundLayers then 1 else nil,
		Size = props.headerSize,
	}
	local props3 = {
		onActivated = onActivated,
		isDisabled = isDisabled,
		ref = ref,
		Size = size,
		AutomaticSize = automaticSize,
		LayoutOrder = layoutOrder,
		tag = tag,
		Selectable = selectable,
		showSelectionBorderWithBackground = isSelected,
		backgroundLayers = backgroundLayers,
		imageScaleType = imageScaleType,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		headerSlot = reactCreateElement(
			ItemCardHeader,
			props2,
			renderPresentationSlot()
		),
		footerSlot = if title
			then React.createElement(ItemCardFooter, {
				title = props.title,
				creatorName = if props.creator then props.creator.name else nil,
				creatorHasVerifiedBadge = if props.creator then props.creator.verified else nil,
				priceLineContent = props.priceLineContent,
				titleTextSize = props.titleTextSize,
				titleMaxLines = if FFlagAXEnableInventorySearch then props.titleMaxLines else nil,
				LayoutOrder = 2,
			})
			else nil,
	}

	return createElement(ItemCard, props3)
end)

return forwardRef