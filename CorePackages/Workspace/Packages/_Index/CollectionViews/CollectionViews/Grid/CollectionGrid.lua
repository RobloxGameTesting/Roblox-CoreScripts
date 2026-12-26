local CollectionViews = script:FindFirstAncestor("CollectionViews")
local parent = CollectionViews.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local ArgCheck = require(parent.ArgCheck)
local Style = require(parent.Style)
local useDesignTokens = Style.useDesignTokens
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local t = require(parent.t)
local DiscoveryUtils = require(parent.DiscoveryUtils)
local validateProps = DiscoveryUtils.validateProps

local useCollectionSizeBindings = require(CollectionViews.useCollectionSizeBindings)
local CollectionHeader = require(CollectionViews.CollectionHeader)
local GridOfCollectionItems = require(CollectionViews.Grid.GridOfCollectionItems)
local CollectionViewTypes = require(CollectionViews.CollectionViewTypes)
local useCollectionLayout = require(CollectionViews.CollectionLayoutStore.useCollectionLayout)

local SharedFlags = require(parent.SharedFlags)

local FFlagLuaAppRfyRevealRows = SharedFlags.FFlagLuaAppRfyRevealRows
local FFlagLuaAppSortHeaderAnchorTag = SharedFlags.FFlagLuaAppSortHeaderAnchorTag
local FFlagSduiCollectionGridRevealRows = SharedFlags.FFlagSduiCollectionGridRevealRows
local FFlagSduiComponentsUseFoundationTokens = SharedFlags.FFlagSduiComponentsUseFoundationTokens

local FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint = SharedFlags.FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint

local strictInterface = t.strictInterface({
	testId = t.optional(t.string),
	Position = t.optional(t.UDim2),
	LayoutOrder = t.optional(t.number),
	ZIndex = if FFlagLuaAppRfyRevealRows or FFlagSduiCollectionGridRevealRows then t.optional(t.number) else nil,
	containerRef = t.optional(t.union(t.table, t.callback)),
	verticalPadding = t.optional(t.number),
	maxNumRows = t.optional(t.number),
	verticalScrollingFrameRef = t.optional(t.table),
	collectionItemSize = t.optional(t.string),
	numColumns = t.optional(t.number),
	items = t.table,
	renderItem = t.callback,
	getItemHeight = t.callback,
	columnGap = t.optional(t.number),
	sideMargin = t.optional(t.number),
	title = t.optional(t.union(t.string, t.callback)),
	subtitle = t.optional(t.string),
	tooltipInfoText = t.optional(t.string),
	onActivateInfoIcon = t.optional(t.callback),
	tooltipSupportsVR = t.optional(t.boolean),
	tooltipSupportsTenFootUi = t.optional(t.boolean),
	onActivateHeader = t.optional(t.callback),
	headerButtonText = t.optional(t.string),
	headerTag = if FFlagLuaAppSortHeaderAnchorTag then t.optional(t.string) else nil,
	onViewableItemsChanged = t.optional(t.callback),
	onContainerSizeChanged = t.optional(t.callback),
	hideHeaderButton = t.optional(t.boolean),
	bufferRowsBelowScreen = t.optional(t.number),
	bufferRowsAboveScreen = t.optional(t.number),
	disableRelativeGap = t.optional(t.boolean),
	headerComponent = t.optional(t.table),
	headerMenuItems = if FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint then t.optional(t.table) else nil,

	thresholdRowsFromBottom = t.optional(t.number),
	onReachedThresholdFromEnd = t.optional(t.union(t.table, t.callback)),
})

local v = {
	numColumns = 0,
	columnGap = 0,
	sideMargin = 0,
	verticalPadding = 0,
}

local function CollectionGrid(props)
	validateProps(strictInterface, props)
	local joined = Cryo.Dictionary.join(v, props)

	local sideMargin = joined.sideMargin
	local collectionLayout = useCollectionLayout(joined.collectionItemSize)
	local numColumns = props.numColumns or collectionLayout.itemsPerRow
	local columnGap = props.columnGap or collectionLayout.gutter
	local verticalPadding = props.verticalPadding or collectionLayout.verticalGap

	ArgCheck.assert(numColumns >= 1)
	ArgCheck.assert(sideMargin >= 0)
	ArgCheck.assert(verticalPadding >= 0)
	ArgCheck.assert(columnGap >= 0)

	local tokens = if FFlagSduiComponentsUseFoundationTokens then useTokens() else useDesignTokens()
	local size_400 = tokens.Size.Size_400

	local itemSizeBinding, _, v2, ref = useCollectionSizeBindings(
		numColumns, columnGap, sideMargin, 0, joined.getItemHeight, joined.onContainerSizeChanged
	)

	local v3 = joined.title and joined.title ~= ""

	return React.createElement("Frame", {
		ref = joined.containerRef,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = joined.Position,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = joined.LayoutOrder,
		ZIndex = if FFlagLuaAppRfyRevealRows or FFlagSduiCollectionGridRevealRows then joined.ZIndex else nil,
		[React.Tag] = if joined.testId then `data-testid={joined.testId}` else nil,
	}, {
		CollectionContent = React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			[React.Change.AbsoluteSize] = v2,
			ref = ref,
		}, {
			UIPadding = if sideMargin > 0
				then React.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, sideMargin),
					PaddingRight = UDim.new(0, sideMargin),
				})
				else nil,

			UIListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, if v3 or joined.headerComponent then size_400 else nil),
			}),
			Header = if joined.headerComponent
				then joined.headerComponent
				else React.createElement(CollectionHeader, {
					LayoutOrder = 1,
					title = joined.title,
					subtitle = joined.subtitle,
					tooltipInfoText = joined.tooltipInfoText,
					onActivateInfoIcon = joined.onActivateInfoIcon,
					tooltipSupportsVR = joined.tooltipSupportsVR,
					tooltipSupportsTenFootUi = joined.tooltipSupportsTenFootUi,
					hideButton = #joined.items < 1 or joined.hideHeaderButton or not v3,
					onActivate = joined.onActivateHeader,
					buttonText = joined.headerButtonText,
					headerTag = if FFlagLuaAppSortHeaderAnchorTag then joined.headerTag else nil,
					menuItems = if FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint
						then joined.headerMenuItems
						else nil,
				}),

			GridOfItems = React.createElement(GridOfCollectionItems, {
				verticalScrollingFrameRef = joined.verticalScrollingFrameRef,
				onViewableItemsChanged = joined.onViewableItemsChanged,
				itemSizeBinding = itemSizeBinding,
				maxNumRows = joined.maxNumRows,
				numColumns = numColumns,
				items = joined.items,
				renderItem = joined.renderItem,
				columnGap = columnGap,
				sideMargin = sideMargin,
				verticalPadding = verticalPadding,
				bufferRowsBelowScreen = joined.bufferRowsBelowScreen,
				bufferRowsAboveScreen = joined.bufferRowsAboveScreen,
				LayoutOrder = 2,
				disableRelativeGap = joined.disableRelativeGap,
				thresholdRowsFromBottom = joined.thresholdRowsFromBottom,
				onReachedThresholdFromEnd = joined.onReachedThresholdFromEnd,
			}),
		}),
	})
end

return (React.memo(CollectionGrid))