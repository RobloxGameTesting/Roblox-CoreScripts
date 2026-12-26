local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local CollectionViews = require(parent.CollectionViews)
local CollectionGrid = CollectionViews.CollectionGrid
local CollectionItemSize = CollectionViews.CollectionViewTypes.CollectionItemSize
local useCollectionLayoutParams = CollectionViews.useCollectionLayoutParams
local useCollectionImpressionsSignal = CollectionViews.useCollectionImpressionsSignal

local Impressions = require(parent.Impressions)
local ScreenSizeImpressionsTracker = Impressions.ScreenSizeImpressionsTracker

local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)
local useDynamicSizeMargin = require(ProfilePlatform.Hooks.useDynamicSizeMargin)

local AppPage = require(parent.RobloxAppEnums).AppPage

local ProfileCollectionGridConfig = require(script.Parent.ProfileCollectionGridConfig)

local FFlagProfilePlatformEnableImpressions = require(parent.SharedFlags).FFlagProfilePlatformEnableImpressions

local function SquareCollectionsGridView(props)
	local state, containerRef = React.useState(nil)
	local ref = if FFlagProfilePlatformEnableImpressions then React.useRef(nil) else nil
	local profileAnalyticsContext = if FFlagProfilePlatformEnableImpressions then useProfileAnalyticsContext() else nil

	local scrollViewPositionChangedSignal, fn
	if FFlagProfilePlatformEnableImpressions then
		scrollViewPositionChangedSignal, fn = useCollectionImpressionsSignal(profileAnalyticsContext.scrollViewPositionChangedSignal)
	end

	React.useEffect(function()
		if props.setForwardRef then
			props.setForwardRef(state)
		end
		if FFlagProfilePlatformEnableImpressions then
			ref.current = state
		end
	end, { state })

	local maxNumRows = props.maxNumRows or ProfileCollectionGridConfig.Constants.DEFAULT_MAX_NUM_ROWS
	local v = { sideMargin = 0 }

	local sideMargin, v2 = useDynamicSizeMargin()

	local collectionLayoutParams = useCollectionLayoutParams(CollectionItemSize.Small, state, false, v)

	local v3 = if FFlagProfilePlatformEnableImpressions
		then React.useCallback(function(vector2: Vector2)
			if props.onContainerSizeChanged then
				props.onContainerSizeChanged(vector2)
			end
			fn()
		end, { props.onContainerSizeChanged, fn })
		else nil

	local v4 = if FFlagProfilePlatformEnableImpressions
		then React.useCallback(function(a: number, b: number)
			if props.onViewableItemsChanged then
				props.onViewableItemsChanged(a, b)
			end
			fn()
		end, { props.onViewableItemsChanged, fn })
		else nil

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
		[React.Change.AbsoluteSize] = v2,
	}, {
		CollectionGrid = React.createElement(CollectionGrid, {
			columnGap = collectionLayoutParams.columnGap,
			containerRef = containerRef,
			getItemHeight = props.getItemHeight,
			headerButtonText = props.headerButtonText,
			hideHeaderButton = props.hideHeaderButton,
			items = props.items,
			LayoutOrder = props.layoutOrder,
			maxNumRows = maxNumRows,
			numColumns = props.overrides and props.overrides.numColumns or collectionLayoutParams.numColumns,
			onActivateHeader = props.onActivateHeader,
			onActivateInfoIcon = props.onActivateInfoIcon,
			onContainerSizeChanged = if FFlagProfilePlatformEnableImpressions then v3 else props.onContainerSizeChanged,
			onViewableItemsChanged = if FFlagProfilePlatformEnableImpressions then v4 else props.onViewableItemsChanged,
			verticalScrollingFrameRef = props.verticalScrollingFrameRef,
			renderItem = props.renderItem,
			sideMargin = sideMargin,
			subtitle = props.subtitle,
			title = props.title,
			tooltipInfoText = props.tooltipInfoText,
			verticalPadding = collectionLayoutParams.verticalPadding,
		}),
		ScreenSizeImpressionsTracker = if FFlagProfilePlatformEnableImpressions and props.impressionsTag and props.sendImpressions
			then React.createElement(ScreenSizeImpressionsTracker, {
				pageContext = AppPage.ProfilePlatform,
				parentRef = ref,
				impressionsTag = props.impressionsTag,
				scrollViewPositionChangedSignal = scrollViewPositionChangedSignal,
				sendImpressions = props.sendImpressions,
			})
			else nil,
	})
end

return SquareCollectionsGridView