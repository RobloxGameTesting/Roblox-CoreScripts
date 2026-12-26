local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)

local AddNewCard = require(AvatarWorkshop.Components.AddNewCard.AddNewCard)
local Corner = require(AvatarWorkshop.Enums.Corner)
local FFlagAXAvatarWorkshopPinning = require(AvatarWorkshop.Flags.FFlagAXAvatarWorkshopPinning)
local FFlagAXAvatarWorkshopOutfitBackgrounds = require(AvatarWorkshop.Flags.FFlagAXAvatarWorkshopOutfitBackgrounds)
local ItemCard = require(AvatarWorkshop.Components.ItemCard.ItemCard)
local FFlagAvatarWorkshopCompatibilityWarnings = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopCompatibilityWarnings)
local PresetAvatarsBanner = require(AvatarWorkshop.Components.AvatarCompatibility.PresetAvatarsBanner)
local ItemSlotsLayoutContext = require(AvatarWorkshop.Components.Layouts.ItemSlotsLayoutContext)
local TileShape = require(AvatarWorkshop.Constants.TileShape)
local VirtualizedGrid = require(AvatarWorkshop.Components.VirtualizedGrid.VirtualizedGrid)
local InventoryGridConstants = require(script.Parent.InventoryGridConstants)
local InventoryGridTypes = require(script.Parent.InventoryGridTypes)

local IconName = Foundation.Enums.IconName
local IconVariant = Foundation.Enums.IconVariant
local InputSize = Foundation.Enums.InputSize
local useLocalization = Localization.Hooks.useLocalization

local list = {
	{
		corner = Corner.TopRight,
		name = IconName.Pin,
		variant = IconVariant.Filled,
		testId = "--avatar-workshop-itemcard-pinned-badge",
	},
}

local list2 = {
	{
		corner = Corner.TopLeft,
		name = IconName.CircleI,
		testId = "avatar-workshop-compatibility-flag",
	},
}

local list3 = {
	list2[1],
	list[1],
}

local function getCornerIcons(props) -- 1 equivalent call inferred from this helper
	local isPinned = FFlagAXAvatarWorkshopPinning and props.isPinned
	if FFlagAvatarWorkshopCompatibilityWarnings and props.showCompatibilityFlag then
		return if isPinned then list3 else list2
	end
	return if isPinned then list else nil
end

local function renderItem(props, tileShape, showPresetBanner: boolean?)
	if props.id == InventoryGridConstants.ADD_NEW_ITEM_ID then
		return React.createElement(AddNewCard, {
			onActivated =
				if FFlagAvatarWorkshopCompatibilityWarnings and showPresetBanner then nil else props.onActivated,
			tileShape = tileShape,
		})
	end
	return React.createElement(ItemCard, {
		image = props.image,
		backgroundImage = if FFlagAXAvatarWorkshopOutfitBackgrounds then props.backgroundImage else nil,
		title = props.title,
		tileShape = tileShape,
		isSelected = props.isSelected,
		cornerIcons = getCornerIcons(props), -- inferred equivalent call
		showDetails = false,
		onActivated = if FFlagAvatarWorkshopCompatibilityWarnings and showPresetBanner then nil else props.onActivated,
	})
end

local function keyExtractor(p)
	return p.id
end

local function renderFooter(props, localization)
	if props.isLoadingNextPage then
		return React.createElement(
			Foundation.View,
			{ tag = "align-x-center size-full-0 auto-y padding-medium" },
			{
				Loading = React.createElement(Foundation.Loading),
			}
		)
	end

	if props.hasNextPageError then
		return React.createElement(
			Foundation.View,
			{ tag = "col align-x-center gap-small size-full-0 auto-y padding-medium" },
			{
				Message = React.createElement(Foundation.Text, {
					tag = "auto-xy text-body-small content-muted",
					Text = localization.loadMoreItemsError,
					LayoutOrder = 1,
				}),
				Retry = React.createElement(Foundation.Button, {
					testId = "--avatar-workshop-inventorygrid-button-retry-next-page",
					size = InputSize.Small,
					text = localization.tryAgain,
					onActivated = props.onRetry,
					LayoutOrder = 2,
				}),
			}
		)
	end

	return nil
end

local function insetFromTop(state, offset: number)
	return React.createElement(Foundation.View, {
		tag = "size-full",
		padding = { top = UDim.new(0, offset) },
	}, { State = state })
end

local function InventoryGridContent(props, p: string)
	local testId = if FFlagAvatarWorkshopCompatibilityWarnings then p else "InventoryGridView"
	local localization = useLocalization({
		loadItemsError = "Feature.AvatarWorkshop.Message.LoadItemsError",
		loadMoreItemsError = "Feature.AvatarWorkshop.Message.LoadMoreItemsError",
		noItemsOwned = "Feature.AvatarWorkshop.Message.NoItemsOwned",
		tryAgain = "Feature.AvatarWorkshop.Action.TryAgain",
	})

	local itemSlotsLayout = React.useContext(ItemSlotsLayoutContext)
	local contentInsetTop = itemSlotsLayout.contentInsetTop

	local tileShape = props.tileShape
	local showPresetBanner = if FFlagAvatarWorkshopCompatibilityWarnings then props.showPresetBanner == true else nil
	local renderItem2 = React.useCallback(function(props)
		return renderItem(props, tileShape, showPresetBanner)
	end, if FFlagAvatarWorkshopCompatibilityWarnings then { tileShape, showPresetBanner } else { tileShape })

	if props.hasFetchError then
		return insetFromTop(
			React.createElement(Foundation.View, {
				tag = "size-full padding-large",
				testId = testId,
			}, {
				ErrorState = React.createElement(Foundation.Empty, {
					text = localization.loadItemsError,
					button = {
						text = localization.tryAgain,
						onActivated = props.onRetry,
					},
				}),
			}),
			contentInsetTop
		)
	end

	if props.isLoadingInitialPage then
		return insetFromTop(
			React.createElement(Foundation.View, {
				tag = "align-x-center align-y-center size-full",
				testId = testId,
			}, {
				Loading = React.createElement(Foundation.Loading),
			}),
			contentInsetTop
		)
	end

	if props.isEmpty then
		return insetFromTop(
			React.createElement(Foundation.View, {
				tag = "size-full padding-large",
				testId = testId,
			}, {
				EmptyState = React.createElement(Foundation.Empty, {
					text = localization.noItemsOwned,
				}),
			}),
			contentInsetTop
		)
	end

	return React.createElement(Foundation.View, {
		tag = "size-full padding-x-large",
		testId = testId,
	}, {
		Grid = React.createElement(VirtualizedGrid, {
			data = props.items,
			fallbackNumColumns = props.fallbackNumColumns,
			minItemWidth = props.minItemWidth,
			minColumns = props.minColumns,
			lastMeasuredGridWidth = props.lastMeasuredGridWidth,
			onGridWidthChanged = props.onGridWidthChanged,
			rowGap = props.rowGap,
			columnGap = props.columnGap,
			contentPaddingTop = props.contentPaddingY + contentInsetTop,
			contentPaddingBottom = props.contentPaddingY,
			renderItem = renderItem2,
			keyExtractor = keyExtractor,
			onEndReached = props.onEndReached,
			onScroll = itemSlotsLayout.onContentScrolled,
			ListFooterSlot = renderFooter(props, localization),
		}),
	})
end

local function InventoryGridView(props)
	if not FFlagAvatarWorkshopCompatibilityWarnings or props.showPresetBanner ~= true then
		return InventoryGridContent(props, "InventoryGridView")
	end

	return React.createElement(
		Foundation.View,
		{ tag = "col gap-medium size-full padding-top-medium", testId = "InventoryGridView" },
		{
			Banner = React.createElement(
				Foundation.View,
				{ tag = "size-full-0 auto-y padding-x-large", LayoutOrder = 1 },
				{
					Banner = React.createElement(PresetAvatarsBanner),
				}
			),

			GridContent = React.createElement(
				Foundation.View,
				{
					tag = "fill size-full-0",
					GroupTransparency = 0.6,
					LayoutOrder = 2,
					testId = "avatar-workshop-inventory-grid-content",
				},
				{
					Grid = InventoryGridContent(props, "avatar-workshop-inventory-grid-state"),
				}
			),
		}
	)
end

return InventoryGridView