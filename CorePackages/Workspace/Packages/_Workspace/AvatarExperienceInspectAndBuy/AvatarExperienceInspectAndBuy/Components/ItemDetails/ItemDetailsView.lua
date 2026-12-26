local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local LocalizationService = game:GetService("LocalizationService")
local parent = AvatarExperienceInspectAndBuy.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local BundleAssetsList = require(AvatarExperienceInspectAndBuy.Components.ItemDetails.BundleAssetsList)
local Enums = Foundation.Enums
local ItemHeader = require(AvatarExperienceInspectAndBuy.Components.Common.ItemHeader)
local useConvertedItemData = require(AvatarExperienceInspectAndBuy.Hooks.useConvertedItemData)
local useItemExperienceInfo = require(AvatarExperienceInspectAndBuy.Hooks.useItemExperienceInfo)
local ControlBar = require(AvatarExperienceInspectAndBuy.Components.ItemDetails.ControlBar)
local ResellableInstancesLabel = require(AvatarExperienceInspectAndBuy.Components.ItemDetails.ResellableInstancesLabel)
local ItemInfoLabels = require(AvatarExperienceInspectAndBuy.Components.ItemDetails.ItemInfoLabels)
local NumberLocalization = require(parent.Localization).NumberLocalization
local useItemStatusLocalization = require(AvatarExperienceInspectAndBuy.Hooks.useItemStatusLocalization)
local itemDetailsUtils = require(AvatarExperienceInspectAndBuy.Utils.itemDetailsUtils)
local isCollectible = itemDetailsUtils.isCollectible
local isInExperienceCreationPlayable = itemDetailsUtils.isInExperienceCreationPlayable
local isTradeable = itemDetailsUtils.isTradeable
local getCreatorName = itemDetailsUtils.getCreatorName
local getOriginalPrice = itemDetailsUtils.getOriginalPrice
local getQuantitySold = itemDetailsUtils.getQuantitySold
local ViewportLayout = require(AvatarExperienceInspectAndBuy.Components.ItemsView.ViewportLayout)
local getItemThumbnailUrl = require(AvatarExperienceInspectAndBuy.Utils.getItemThumbnailUrl)
local SubheaderLabelPrice = require(AvatarExperienceInspectAndBuy.Components.Common.SubheaderLabelPrice)
local getPriceStatus = require(AvatarExperienceInspectAndBuy.Utils.getPriceStatus)
local getPriceInRobux = itemDetailsUtils.getPriceInRobux
local isItemAvailableForTryOn = require(AvatarExperienceInspectAndBuy.Utils.isItemAvailableForTryOn)
local BackButton = require(AvatarExperienceInspectAndBuy.Components.Common.BackButton)
local formatNumber = require(AvatarExperienceInspectAndBuy.Utils.formatNumber)

local Types = require(AvatarExperienceInspectAndBuy.Types)
local ViewType = require(AvatarExperienceInspectAndBuy.Enums.ViewType)
local useTokens = Foundation.Hooks.useTokens
local BuyActionBar = require(AvatarExperienceInspectAndBuy.Components.Common.BuyActionBar)

local PriceStatus = require(AvatarExperienceInspectAndBuy.Enums.PriceStatus)

local function fn(view, tokens)
	if view == ViewType.WideLandscape then
		return {
			PaddingTop = UDim.new(0, tokens.Padding.XSmall),
			PaddingLeft = UDim.new(0, tokens.Padding.Medium),
			PaddingRight = UDim.new(0, tokens.Padding.Medium),
			PaddingBottom = UDim.new(0, tokens.Padding.XXLarge),
		}
	elseif view == ViewType.Wide then
		return {
			PaddingTop = UDim.new(0, tokens.Padding.XSmall),
			PaddingBottom = UDim.new(0, tokens.Padding.XLarge),
			PaddingLeft = UDim.new(0, tokens.Margin.Large * 2),
			PaddingRight = UDim.new(0, tokens.Margin.Large * 2),
		}
	end

	return {
		PaddingTop = UDim.new(0, tokens.Padding.XSmall),
		PaddingBottom = UDim.new(0, tokens.Padding.XLarge),
		PaddingLeft = UDim.new(0, tokens.Padding.XXLarge),
		PaddingRight = UDim.new(0, tokens.Padding.XXLarge),
	}
end

local function fn2(view, tokens)
	if view == ViewType.WideLandscape then
		return {
			left = UDim.new(0, tokens.Padding.Large),
			right = UDim.new(0, tokens.Padding.Large),
			bottom = UDim.new(0, tokens.Padding.XXLarge),
		}
	end

	return {
		bottom = UDim.new(0, tokens.Padding.XXLarge),
	}
end

local function fn3(view, p, tokens): UDim2
	if view == ViewType.Compact then
		return UDim2.new(1, 0, 1, -p.buyActionBarOffset - p.backButtonOffset - tokens.Padding.Small)
	end
	return UDim2.new(1, 0, 1, -p.backButtonOffset - tokens.Padding.Small)
end

local function fn4(view): number -- 2 equivalent calls inferred from this helper
	if view == ViewType.Wide then
		return 2.5
	end
	return 2
end

local function ItemDetailsView(props)
	local tokens = useTokens()
	local itemData = useConvertedItemData(props.item)
	local creatingUniverseId = if itemData then itemData.creatingUniverseId else nil
	local itemExperienceInfo = useItemExperienceInfo(creatingUniverseId)
	local priceStatus = getPriceStatus(itemData)
	local isWideLandscape = props.view == ViewType.WideLandscape
	local isCompact = props.view == ViewType.Compact
	local isWide = props.view == ViewType.Wide
	local itemStatusLocalization = useItemStatusLocalization(itemData)
	local props2 = fn(props.view, tokens)
	local buyActionBarOffset = props.buyActionBarOffset or 0
	local size_1000 = tokens.Size.Size_1000

	local itemInfoLabels = {
		{
			key = "Category",
			isVisible = true,
			labelProps = {
				leftLabel = itemStatusLocalization.category,
				rightLabel = if itemData then itemStatusLocalization[itemData.itemSubType] else "",
			},
		},
		{
			key = "QuantitySold",
			isVisible = isCollectible(itemData),
			labelProps = {
				leftLabel = itemStatusLocalization.quantitySold,
				rightLabel = getQuantitySold(itemData, props.formatNumber),
			},
		},
		{
			key = "OriginalPrice",
			isVisible = isCollectible(itemData),
			labelProps = {
				leftLabel = itemStatusLocalization.originalPrice,
				rightLabel = getOriginalPrice(itemData, itemStatusLocalization.na, props.formatNumber),
			},
		},
		{
			key = "Tradeable",
			isVisible = isCollectible(itemData),
			labelProps = {
				leftLabel = itemStatusLocalization.tradeable,
				rightLabel = if isTradeable(itemData) then itemStatusLocalization.yes else itemStatusLocalization.no,
			},
		},
	}

	table.insert(itemInfoLabels, {
		key = "MadeIn",
		isVisible = isInExperienceCreationPlayable(itemExperienceInfo),
		labelProps = {
			leftLabel = itemStatusLocalization.madein,
			rightLabel = React.createElement(Foundation.View, {
				LayoutOrder = 2,
				tag = "auto-xy",
				onActivated = function()
					if props.openAttributionOverlay then
						props.openAttributionOverlay(itemExperienceInfo)
					end
				end,
			}, {
				AttributionLabel = React.createElement(
					Foundation.View,
					{ tag = "auto-xy row gap-small align-y-center" },
					{
						ExperienceName = itemExperienceInfo and React.createElement(Foundation.Text, {
							LayoutOrder = 1,
							tag = "auto-xy text-title-medium content-default",
							Text = itemExperienceInfo.name,
						}) or nil,
						ArrowIcon = itemExperienceInfo and React.createElement(Foundation.Icon, {
							LayoutOrder = 2,
							name = Enums.IconName.ArrowSmallRight,
							variant = Enums.IconVariant.Filled,
							size = Enums.IconSize.Medium,
							style = tokens.Color.Content.Default,
						}) or nil,
					}
				),
			}),
		},
	})

	local createElement = React.createElement
	local view = Foundation.View
	local props3 = { tag = "size-full" }
	local buttonContainer = React.createElement(Foundation.View, {}, {
		BackButton = React.createElement(BackButton, {
			onBackButtonClick = props.onItemDetailsClosed,
			Size = UDim2.new(0, size_1000, 1, 0),
			Position = UDim2.new(0, tokens.Padding.Small, 0, tokens.Padding.Small),
		}),
	})
	local reactCreateElement = React.createElement
	local props4 = {
		Size = fn3(
			props.view,
			{ buyActionBarOffset = buyActionBarOffset, backButtonOffset = size_1000 },
			tokens
		),
		Position = UDim2.new(0, 0, 0, size_1000 + tokens.Padding.Medium),
		CanvasSize = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 0,
		BorderSizePixel = 0,
	}
	local uiPadding = React.createElement("UIPadding", props2)
	local uiListLayout = React.createElement("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		Padding = UDim.new(0, tokens.Padding.Small),
	})

	local viewportLayout
	if isCompact or isWide then
		viewportLayout = React.createElement(ViewportLayout, {
			view = props.view,
			LayoutOrder = 1,
			thumbnailUrl = getItemThumbnailUrl(props.item) or "",
			viewportProps = {
				Size = UDim2.new(
					0,
					tokens.Size.Size_3000 * fn4(props.view), -- inferred equivalent call
					0,
					tokens.Size.Size_3000 * fn4(props.view) -- inferred equivalent call
				),
			},
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			renderTryOnViewport = props.renderTryOnViewport,
			tryOnState = props.tryOnState,
		})
	end

	local header = React.createElement(ItemHeader, {
		LayoutOrder = 1,
		headerHeight = tokens.Size.Size_1300,
		purchaseButtonProps = props.purchaseButtonProps,
		padding = fn2(props.view, tokens),
		header = React.createElement(Foundation.Text, {
			LayoutOrder = 1,
			tag = "auto-xy text-heading-small content-emphasis text-truncate-end",
			Text = itemData and itemData.name or "",
		}),
		subheader = if isWide
			then React.createElement(SubheaderLabelPrice, {
				subheaderText = {
					leftSlotLabel = getCreatorName(itemData),
					rightSlotPrice = formatNumber(getPriceInRobux(itemData, priceStatus)),
				},
				priceStatus = priceStatus,
				LayoutOrder = 2,
			})
			else React.createElement(Foundation.Text, {
				LayoutOrder = 2,
				tag = "auto-xy text-body-large content-emphasis text-truncate-end",
				Text = getCreatorName(itemData),
			}),
	})
	local createElement2 = React.createElement
	local foundationView = Foundation.View
	local props5 = {
		tag = "auto-xy col align-x-left align-y-top gap-small",
		LayoutOrder = 2,
	}

	local uiPadding2
	if isWideLandscape then
		uiPadding2 = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, tokens.Padding.Large),
			PaddingRight = UDim.new(0, tokens.Padding.Large),
		})
	end

	local createElement3 = React.createElement

	local favoritesBadge = {
		text = if itemData and itemData.favoritesDetails and itemData.favoritesDetails.numFavorites
			then NumberLocalization.abbreviate(
				itemData.favoritesDetails.numFavorites,
				LocalizationService.RobloxLocaleId
			)
			else nil,

		iconVariant = if itemData and itemData.favoritesDetails and itemData.favoritesDetails.isFavorited
			then Enums.IconVariant.Filled
			else Enums.IconVariant.Regular,
		onActivated = function()
			if itemData and itemData.favoritesDetails then
				props.onToggleFavorite(props.item, itemData.favoritesDetails.isFavorited or false)
			end
		end,
		LayoutOrder = 1,
	}
	local tryOnBadge

	if itemData and isItemAvailableForTryOn(props.localPlayerModel, itemData) then
		tryOnBadge = {
			text = itemStatusLocalization.tryOn,
			iconVariant =
				if props.tryOnState.isTryOnEnabled then Enums.IconVariant.Filled else Enums.IconVariant.Regular,
			onActivated = function()
				if itemData then
					props.onToggleTryOn({
						itemId = itemData.id,
						itemType = itemData.itemType,
						itemSubType = itemData.itemSubType,
						assetsInBundle = itemData.assetsInBundle,
					})
				end
			end,
			LayoutOrder = 2,
		}
	else
		tryOnBadge = nil
	end

	local props6 = {
		LayoutOrder = 1,
		favoritesBadge = favoritesBadge,
		tryOnBadge = tryOnBadge,
	}
	local children = {
		UIPadding = uiPadding2,
		ControlBar = createElement3(ControlBar, props6),

		DescriptionLabel = React.createElement(Foundation.Text, {
			LayoutOrder = 3,
			tag = "auto-xy text-body-medium content-emphasis text-truncate-end text-align-x-left text-wrap padding-bottom-large padding-top-large",
			Text = if itemData then itemData.description else "",
		}),
		ResellableInstancesLabel = if isCollectible(itemData) and itemData and itemData.collectibleItemDetails and itemData.collectibleItemDetails.resellableCount > 0
			then React.createElement(ResellableInstancesLabel, {
				ownedItemsLabel = itemStatusLocalization.ownedItems,
				padding = {
					top = UDim.new(0, tokens.Padding.Large),
				},
				LayoutOrder = 3,
			})
			else nil,

		ItemInfoLabels = React.createElement(ItemInfoLabels, {
			LayoutOrder = 5,
			itemInfoLabels = itemInfoLabels,
		}),
		BundleAssetsList = if itemData and itemData.assetsInBundle and #itemData.assetsInBundle > 0
			then React.createElement(BundleAssetsList, {
				itemData = itemData,
				headerLabel = itemStatusLocalization.includedParts,
				view = props.view,
				LayoutOrder = 6,
			})
			else nil,
	}

	local children2 = {
		UIPadding = uiPadding,
		UIListLayout = uiListLayout,
		ViewportLayout = viewportLayout,
		Header = header,
		DetailsContainer = createElement2(foundationView, props5, children),
	}

	local children3 = {
		ButtonContainer = buttonContainer,
		ScrollingFrame = reactCreateElement("ScrollingFrame", props4, children2),
	}
	return createElement(view, props3, children3)
end

return ItemDetailsView