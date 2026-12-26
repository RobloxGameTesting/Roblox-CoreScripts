local CollectionViews = script:FindFirstAncestor("CollectionViews")
local parent = CollectionViews.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local ArgCheck = require(parent.ArgCheck)
local Style = require(parent.Style)
local useDesignTokens = Style.useDesignTokens
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local FFlagSduiComponentsUseFoundationTokens = require(parent.SharedFlags).FFlagSduiComponentsUseFoundationTokens
local Responsive = require(parent.Responsive)
local useLastInput = Responsive.useLastInput
local usePreferredInput = Responsive.usePreferredInput
local useIsSpatial = Responsive.useIsSpatial
local t = require(parent.t)
local DiscoveryUtils = require(parent.DiscoveryUtils)
local validateProps = DiscoveryUtils.validateProps

local useCollectionSizeBindings = require(CollectionViews.useCollectionSizeBindings)
local useScrollButtonHandlers = require(CollectionViews.Carousel.useScrollButtonHandlers)
local useCarouselScrollingBinding = require(CollectionViews.Carousel.useCarouselScrollingBinding)
local CollectionBackgroundMural = require(CollectionViews.Carousel.CollectionBackgroundMural)
local CollectionHeader = require(CollectionViews.CollectionHeader)
local ScrollingRowOfCollectionItems = require(CollectionViews.Carousel.ScrollingRowOfCollectionItems)
local maybeForceDarkTheme = require(CollectionViews.maybeForceDarkTheme)
local CarouselScrollButtons = require(CollectionViews.Carousel.CarouselScrollButtons)

local CollectionViewTypes = require(CollectionViews.CollectionViewTypes)
local useCollectionLayout = require(CollectionViews.CollectionLayoutStore.useCollectionLayout)

local AppComposition = require(parent.AppComposition)
local CompositionTags = AppComposition.CompositionTags

local FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint = require(parent.SharedFlags).FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint

local strictInterface = t.strictInterface({
	testId = t.optional(t.string),
	Position = t.optional(t.UDim2),
	LayoutOrder = t.optional(t.number),
	containerRef = t.optional(t.union(t.table, t.callback)),
	scrollingFrameRef = t.optional(t.table),
	onScrollingFrameRefCallback = t.optional(t.callback),
	numColumns = t.optional(t.number),
	fractionalItemAmount = t.optional(t.number),
	items = t.table,
	renderItem = t.callback,
	getItemHeight = t.callback,
	columnGap = t.optional(t.number),
	sideMargin = t.optional(t.number),
	backgroundMuralUrl = t.optional(t.string),
	title = t.optional(t.union(t.string, t.callback)),
	subtitle = t.optional(t.string),
	tooltipInfoText = t.optional(t.string),
	onActivateInfoIcon = t.optional(t.callback),
	tooltipSupportsVR = t.optional(t.boolean),
	tooltipSupportsTenFootUi = t.optional(t.boolean),
	onActivateHeader = t.optional(t.callback),
	onActivateSubtitle = t.optional(t.callback),
	headerButtonText = t.optional(t.string),
	onViewableItemsChanged = t.optional(t.callback),
	onContainerSizeChanged = t.optional(t.callback),
	onChangeCanvasPosition = t.optional(t.callback),
	onReachedThresholdFromEnd = t.optional(t.union(t.callback, t.table)),
	thresholdFromEnd = t.optional(t.number),
	scrollingEnabledOverride = t.optional(t.boolean),
	shouldShowScrollButtonsOverride = t.optional(t.boolean),
	hideHeaderButton = t.optional(t.boolean),
	maxItemsToShow = t.optional(t.number),
	numItemsToRenderOffScreen = t.optional(t.number),
	onScrollButtonEnter = t.optional(t.callback),
	onScrollButtonLeave = t.optional(t.callback),
	AutomaticSize = t.optional(t.enum(Enum.AutomaticSize)),
	headerComponent = t.optional(t.table),
	headerMenuItems = if FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint then t.optional(t.table) else nil,
	collectionItemSize = t.optional(t.string),
	enableHoverOverflow = t.optional(t.boolean),
	hideSubtitleChevron = t.optional(t.boolean),
})

local v = {
	numColumns = 0,
	fractionalItemAmount = 0,
	columnGap = 0,
	sideMargin = 0,
}

local function isScrollingEnabled(scrollingEnabledOverride: boolean?, _: boolean?): boolean? -- 1 equivalent call inferred from this helper
	if scrollingEnabledOverride ~= nil then
		return scrollingEnabledOverride
	end
	return true
end

local function areScrollButtonsEnabled(
	lastInput: string,
	_: string,
	scrollingEnabled: boolean,
	shouldShowScrollButtonsOverride: boolean?,
	isSpatial: boolean
): boolean? -- 1 equivalent call inferred from this helper
	if not scrollingEnabled then
		return false
	end
	if shouldShowScrollButtonsOverride ~= nil then
		return shouldShowScrollButtonsOverride
	end

	return lastInput == Responsive.Input.Pointer or isSpatial
end

local function CollectionCarousel(props)
	validateProps(strictInterface, props)
	local joined = Cryo.Dictionary.join(v, props)

	local sideMargin = joined.sideMargin
	local collectionLayout = useCollectionLayout(props.collectionItemSize)
	local numColumns = props.numColumns or collectionLayout.itemsPerRow
	local columnGap = props.columnGap or collectionLayout.gutter
	local carouselPeek = if props.collectionItemSize then collectionLayout.carouselPeek or 0 else nil

	ArgCheck.assert(numColumns >= 1)
	ArgCheck.assert(sideMargin >= 0)
	ArgCheck.assert(joined.fractionalItemAmount >= 0)
	ArgCheck.assert(columnGap >= 0)

	local ref = React.useRef(nil)

	local onScrollingFrameRefCallback = React.useCallback(function(current)
		ref.current = current

		if joined.onScrollingFrameRefCallback then
			joined.onScrollingFrameRefCallback(current)
		end
		if joined.scrollingFrameRef then
			joined.scrollingFrameRef.current = current
		end
	end, { joined.onScrollingFrameRefCallback, joined.scrollingFrameRef })

	local lastInput = useLastInput()
	local preferredInput = usePreferredInput()
	local isSpatial = useIsSpatial()

	local hideHeaderButton = joined.hideHeaderButton or preferredInput == Responsive.Input.Directional

	local scrollingEnabled = isScrollingEnabled(joined.scrollingEnabledOverride) -- inferred equivalent call

	local totalItemsOnCanvas = math.min(joined.maxItemsToShow or #joined.items, #joined.items)
	if not scrollingEnabled then
		totalItemsOnCanvas = math.min(numColumns, totalItemsOnCanvas)
	end
	ArgCheck.assert(totalItemsOnCanvas >= 0)

	local fractionalItemAmount
	if scrollingEnabled and totalItemsOnCanvas > numColumns then
		fractionalItemAmount = joined.fractionalItemAmount
	else
		fractionalItemAmount = 0
	end

	local itemSizeBinding, containerSizeBinding, v2, ref2 = useCollectionSizeBindings(
		numColumns,
		columnGap,
		sideMargin,
		fractionalItemAmount,
		joined.getItemHeight,
		joined.onContainerSizeChanged,
		carouselPeek
	)

	local areScrollButtonsEnabled2 = areScrollButtonsEnabled( -- inferred equivalent call
		lastInput,
		nil,
		scrollingEnabled,
		joined.shouldShowScrollButtonsOverride,
		isSpatial
	)

	local handleScrollLeft, handleScrollRight, leftScrollingEnabled, rightScrollingEnabled = useScrollButtonHandlers(
		ref,
		totalItemsOnCanvas,
		areScrollButtonsEnabled2,
		numColumns,
		itemSizeBinding,
		columnGap,
		nil
	)

	local carouselScrollingBinding = useCarouselScrollingBinding(ref, joined.enableHoverOverflow == true)
	local halfColumnGap = columnGap * 0.5
	local size = React.useMemo(function()
		if not joined.enableHoverOverflow then
			return nil
		end
		return React.joinBindings({ itemSizeBinding, carouselScrollingBinding }):map(function(list): UDim2
			local item = list[1]
			local item2 = list[2]
			return UDim2.new(1, if item2 then 0 else -halfColumnGap * 2, 0, item.Y)
		end)
	end, { itemSizeBinding, carouselScrollingBinding, halfColumnGap, joined.enableHoverOverflow })
	local position = React.useMemo(function()
		if not joined.enableHoverOverflow then
			return nil
		end
		return carouselScrollingBinding:map(function(value)
			return UDim2.new(0, if value then 0 else halfColumnGap, 0, 500)
		end)
	end, { carouselScrollingBinding, halfColumnGap, joined.enableHoverOverflow })

	local tokens = if FFlagSduiComponentsUseFoundationTokens then useTokens() else useDesignTokens()
	local size_400 = tokens.Size.Size_400
	local size_500 = tokens.Size.Size_500

	local white_100 = tokens.Color.Extended.White.White_100
	local hasBackgroundMuralUrl = joined.backgroundMuralUrl ~= nil
	local v3 = joined.title and joined.title ~= ""
	local scrollingItems = React.createElement(ScrollingRowOfCollectionItems, {
		Position = position,
		Size = size,
		ScrollingEnabled = scrollingEnabled,
		onChangeCanvasPosition = joined.onChangeCanvasPosition,
		onScrollingFrameRefCallback = onScrollingFrameRefCallback,
		itemSizeBinding = itemSizeBinding,
		items = joined.items,
		totalItemsOnCanvas = totalItemsOnCanvas,
		numColumns = numColumns,
		columnGap = columnGap,
		renderItem = joined.renderItem,
		sideMargin = sideMargin,
		numItemsToRenderOffScreen = joined.numItemsToRenderOffScreen,
		onReachedThresholdFromEnd = joined.onReachedThresholdFromEnd,
		thresholdFromEnd = joined.thresholdFromEnd,
		onViewableItemsChanged = joined.onViewableItemsChanged,
		AutomaticSize = joined.AutomaticSize,
	})

	return React.createElement("Frame", {
		ref = joined.containerRef,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = joined.Position,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = joined.LayoutOrder,
		[React.Tag] = if joined.testId then `data-testid={joined.testId}` else nil,
	}, {
		BackgroundMural = joined.backgroundMuralUrl and React.createElement(CollectionBackgroundMural, {
			backgroundMuralUrl = joined.backgroundMuralUrl,
			containerSizeBinding = containerSizeBinding,
			ZIndex = -1,
		}) or nil,
		CollectionContent = React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			[React.Change.AbsoluteSize] = v2,
			ref = ref2,
		}, {
			UIPadding = React.createElement("UIPadding", {
				PaddingTop = if joined.backgroundMuralUrl ~= nil then UDim.new(0, size_500) else nil,

				PaddingLeft = if sideMargin > 0 then UDim.new(0, sideMargin) else nil,
				PaddingRight = if sideMargin > 0 then UDim.new(0, sideMargin) else nil,
			}),
			UIListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, if v3 or joined.headerComponent then size_400 else 0),
			}),
			CollectionHeader = if joined.headerComponent
				then joined.headerComponent
				else maybeForceDarkTheme(
					React.createElement(CollectionHeader, {
						LayoutOrder = 1,
						title = joined.title,
						subtitle = joined.subtitle,
						tooltipInfoText = joined.tooltipInfoText,
						onActivateInfoIcon = joined.onActivateInfoIcon,
						tooltipSupportsVR = joined.tooltipSupportsVR,
						tooltipSupportsTenFootUi = joined.tooltipSupportsTenFootUi,
						hideButton = #joined.items < 1 or hideHeaderButton or not v3,
						onActivate = joined.onActivateHeader,
						onActivateSubtitle = joined.onActivateSubtitle,
						buttonText = joined.headerButtonText,
						titleColor = if hasBackgroundMuralUrl then white_100 else nil,
						subtitleColor = if hasBackgroundMuralUrl then white_100 else nil,
						hideSubtitleChevron = joined.hideSubtitleChevron,
						menuItems = if FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint
							then joined.headerMenuItems
							else nil,
					}),
					hasBackgroundMuralUrl
				),
			Items = React.createElement(
				"Frame",
				{
					Size = if joined.enableHoverOverflow
						then itemSizeBinding:map(function(vector2: Vector2)
							return UDim2.new(1, 0, 0, vector2.Y)
						end)
						else UDim2.new(1, 0, 0, 0),
					AutomaticSize = if not joined.enableHoverOverflow then Enum.AutomaticSize.Y else nil,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					LayoutOrder = 2,
					[React.Tag] = if joined.collectionItemSize and not joined.enableHoverOverflow
						then CompositionTags.Utility.ClipAtMaxWidth
						else nil,
				},
				{
					CarouselClip = if joined.enableHoverOverflow
						then React.createElement("Frame", {
							Size = carouselScrollingBinding:map(function(value)
								return UDim2.new(
									1,
									if value then 0 else halfColumnGap * 2,
									1,
									1000
								)
							end),
							Position = carouselScrollingBinding:map(function(value)
								return UDim2.new(
									0,
									if value then 0 else -halfColumnGap,
									0,
									-500
								)
							end),
							BackgroundTransparency = 1,
							[React.Tag] =
								if joined.collectionItemSize then CompositionTags.Utility.ClipAtMaxWidth else nil,
						}, { ScrollingItems = scrollingItems })
						else nil,

					ScrollingItems = if not joined.enableHoverOverflow then scrollingItems else nil,
					ScrollButtons = if areScrollButtonsEnabled2
						then React.createElement(CarouselScrollButtons, {
							handleScrollLeft = handleScrollLeft,
							handleScrollRight = handleScrollRight,
							leftScrollingEnabled = leftScrollingEnabled,
							rightScrollingEnabled = rightScrollingEnabled,
							ZIndex = 10,
							Size = UDim2.new(1, 2 * sideMargin, 1, 0),
							Position = UDim2.new(0.5, 0, 0, 0),
							AnchorPoint = Vector2.new(0.5, 0),
							buttonOffsetFromEdge = tokens.Size.Size_200,
							onScrollButtonEnter = joined.onScrollButtonEnter,
							onScrollButtonLeave = joined.onScrollButtonLeave,
						})
						else nil,
				}
			),
		}),
	})
end

return (React.memo(CollectionCarousel))