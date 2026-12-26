local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens
local AppBlox = require(parent.AppBlox)
local useAnimateScrollViewToSelection = AppBlox.useAnimateScrollViewToSelection
local AppNavBar = require(parent.AppNavBar)
local useNavBarPlacement = AppNavBar.useNavBarPlacement
local useLastInputMode = require(parent.FocusNavigationUtils).useLastInputMode
local Responsive = require(parent.Responsive)
local usePreferredInput = Responsive.usePreferredInput
local AppCommonLib = require(parent.AppCommonLib)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local ScrollMovementDirection = RobloxAppEnums.ScrollMovementDirection
local SduiCompat = require(parent.SduiCompat)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local DiscoveryTypes = require(parent.DiscoveryTypes)

local CollectionViews = require(parent.CollectionViews)
local CollectionLayoutStoreProvider = CollectionViews.CollectionLayoutStoreProvider

local SduiFeedContext = require(parent.SduiSharedUtilities).SduiFeedContext
local SduiStickyHeader = require(SduiSharedContent.Components.SduiStickyHeader)
local AppPageShell = require(parent.AppPageShell)
local PullToRefreshSpinner = AppPageShell.PullToRefreshSpinner
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local tutils = require(parent.tutils)
local useVerticalScrolledToEndThreshold = require(SduiSharedContent.Components.useVerticalScrolledToEndThreshold)
local useProgressiveRowCap = require(SduiSharedContent.Components.useProgressiveRowCap)
local useProgressiveItemCapOnScroll = require(SduiSharedContent.Components.useProgressiveItemCapOnScroll)
local buildSduiFeedChildren = require(SduiSharedContent.Components.buildSduiFeedChildren)
local SduiFeedImpressionsDetector = require(parent.SduiSharedUtilities).SduiFeedImpressionsDetector
local SduiPoolLayoutStoreWiring = require(parent.SduiSharedUtilities).SduiPoolLayoutStoreWiring
local SduiVerticalFeedRules = require(parent.SduiSharedUtilities).SduiVerticalFeedRules
local useFeedVideoScrollCallbacks = require(parent.SduiSharedUtilities).useFeedVideoScrollCallbacks
local BackToTopButton = require(SduiSharedContent.Components.BackToTopButton)
local ScrollDetector = require(parent.ScrollTelemetry).ScrollDetector

local createScrollIntervalPerformanceTracker = require(parent.IntervalPerformanceTracker).createScrollIntervalPerformanceTracker
local VideoUtils = require(parent.VideoUtils)
local ViewportVideoAutoplaySync = VideoUtils.ViewportVideoAutoplaySync

local SharedFlags = require(parent.SharedFlags)
local FFlagAppIaScrollAway = SharedFlags.FFlagAppIaScrollAway
local FFlagSduiOptionSelectorFeed = SharedFlags.FFlagSduiOptionSelectorFeed
local FFlagLuaAppSduiHomeFriendCarousel = SharedFlags.FFlagLuaAppSduiHomeFriendCarousel
local defineFastInt = game:DefineFastInt("SduiVerticalFeedScrollInitialNumRows", 4)
local defineFastInt2 = game:DefineFastInt("SduiVerticalFeedScrollLoadNumRows", 3)
local defineFastInt3 = game:DefineFastInt("SduiVerticalFeedScrollPreloadDistancePx", 2000)

local defineFastInt4 = game:DefineFastInt("SduiVerticalFeedScrollUnderfillDebounceMs", 50)
local defineFastFlag = game:DefineFastFlag("SduiEnableBackToTop", false)
local FFlagSduiPageCanvasCollectionLayout = SharedFlags.FFlagSduiPageCanvasCollectionLayout
local FFlagLuaAppMediaGalleryGamepadSupport = SharedFlags.FFlagLuaAppMediaGalleryGamepadSupport
local FFlagAppPageShellScrollToTopFocus = SharedFlags.FFlagAppPageShellScrollToTopFocus
local FFlagSduiVerticalFeedScrollTelemetry = SharedFlags.FFlagSduiVerticalFeedScrollTelemetry
local FFlagSduiIndividualFeedItemSpacing = SharedFlags.FFlagSduiIndividualFeedItemSpacing
local FFlagSduiSamePoolFeedItemSpacing = SharedFlags.FFlagSduiSamePoolFeedItemSpacing
local FFlagSduiVerticalFeedShowNavOnScrollTop = require(SduiSharedContent.Flags.FFlagSduiVerticalFeedShowNavOnScrollTop)

local signal = Signals.createSignal(nil)

local v = table.freeze({})

local function getFeedItemRowCount(config, p) -- 1 equivalent call inferred from this helper
	local numberOfRowsGetter = config.numberOfRowsGetter
	if numberOfRowsGetter ~= nil then
		local numberOfRowsGetter2 = numberOfRowsGetter(p)
		if numberOfRowsGetter2 > 0 then
			return numberOfRowsGetter2
		end
	end
	return 1
end

local function useProgressiveRowCapWithScroll(
	configs,
	initialNumToRender: number?,
	progressiveFillRate: number?,
	progressiveFillIntervalMs: number?,
	progressiveFillOnScroll: boolean?,
	scrollingFrameRef,
	ref,
	defineFastInt5: number
)
	local len = if configs then #configs else 0

	local progressiveRowCap, v2 = useProgressiveRowCap(
		len,
		initialNumToRender,
		progressiveFillRate,
		progressiveFillIntervalMs
	)

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			signal(p)
			if not progressiveFillOnScroll then
				return v
			end
			local feedItemRowCounts = table.create(if configs then #configs else 0)
			if configs then
				for k, config in configs do
					feedItemRowCounts[k] = getFeedItemRowCount(config, p) -- inferred equivalent call
				end
			end
			return feedItemRowCounts
		end, tutils.shallowEqual)
	end, { configs, progressiveFillOnScroll })

	local signalState = SignalsReact.useSignalState(computed)

	local progressiveItemCapOnScroll, v3 = useProgressiveItemCapOnScroll(
		signalState,
		defineFastInt,
		defineFastInt2,
		if progressiveFillOnScroll then scrollingFrameRef else nil,
		if progressiveFillOnScroll then ref else nil,
		defineFastInt3,
		defineFastInt5
	)

	if progressiveFillOnScroll then
		return math.min(progressiveRowCap, progressiveItemCapOnScroll), v2 or v3
	end
	return progressiveRowCap, v2
end

local function SduiVerticalFeed(props)
	local analyticsContext = props.analyticsContext
	local sduiContext = props.sduiContext
	local videoPlaybackContext = sduiContext.videoPlaybackContext
	local feedItems = if FFlagSduiOptionSelectorFeed then props.feedItems else nil
	local loadingFeedItems = if FFlagSduiOptionSelectorFeed then props.loadingFeedItems else nil
	local configs = loadingFeedItems or props.feedItems
	local debugName = props.debugName
	local contentTag = props.contentTag or props.defaultContentTag
	local flag = contentTag ~= nil and contentTag ~= ""

	local tokens = useTokens()

	local hasStickyItems = props.stickyItems ~= nil and #props.stickyItems > 0
	local hasOnRefresh = props.onRefresh ~= nil
	local stickyContentTag = props.stickyContentTag or props.defaultStickyContentTag
	local stickyBackgroundStyle = props.stickyBackgroundStyle or tokens.Color.Surface.Surface_0

	local stickyPaddingTop = props.stickyPaddingTop or tokens.Gap.Medium
	local stickyPaddingBottom = props.stickyPaddingBottom or tokens.Gap.Medium
	local gapBetweenStickyItems = props.gapBetweenStickyItems or tokens.Gap.Medium
	local gapAfterStickyItems = props.gapAfterStickyItems or tokens.Gap.Medium
	local navBarPlacement = useNavBarPlacement()
	local impressionsTag = props.impressionsTag or sduiContext.routeName or sduiContext.appPage
	local impressionsTag2 = if FFlagSduiOptionSelectorFeed and not loadingFeedItems then impressionsTag else nil
	local selectionBehaviors, selectionBehaviorRight = SduiVerticalFeedRules.getSelectionBehaviors(
		navBarPlacement,
		props.selectionBehaviorLeft,
		props.selectionBehaviorRight
	)
	local preferredInput = usePreferredInput()
	local scrollBarThickness = props.scrollBarThickness or (if preferredInput == Responsive.Input.Pointer then 4 else 0)

	local container, setContainer = React.useState(nil)

	local ref = React.useRef(nil)
	local ref2
	if FFlagSduiOptionSelectorFeed and props.ownedScrollingFrameRef then
		ref2 = props.ownedScrollingFrameRef
	else
		ref2 = ref
	end

	local scrollingFrameRef = props.scrollingFrameRef or ref2

	local ref3 = React.useRef(nil)

	local ref4 = React.useRef(nil)
	if ref4.current == nil then
		ref4.current = AppCommonLib.Signal.new()
	end
	local callback = React.useCallback(function()
		ref4.current:fire()
	end, {})

	if FFlagSduiOptionSelectorFeed then
		local current = loadingFeedItems ~= nil
		local ref5 = React.useRef(false)
		React.useEffect(function()
			if ref5.current and not current then
				callback()
			end
			ref5.current = current
		end, { current, callback })
	end

	local ref5
	local callback2
	if FFlagLuaAppSduiHomeFriendCarousel then
		ref5 = React.useRef(nil)
		if ref5.current == nil then
			ref5.current = if props.refreshSignal then props.refreshSignal else AppCommonLib.Signal.new()
		end

		callback2 = React.useCallback(function()
			if ref5.current then
				ref5.current:fire()
			end

			if props.onRefresh then
				return props.onRefresh()
			end

			return nil
		end, { props.onRefresh, ref5 })
	end

	local ref6 = React.useRef(0)
	local ref7 = React.useRef(ScrollMovementDirection.Backward)
	local callback3 = React.useCallback(function(scrollingFrame)
		callback()
		local onScrollDirectionChanged = props.onScrollDirectionChanged
		if FFlagSduiVerticalFeedShowNavOnScrollTop and FFlagAppIaScrollAway then
			local y = scrollingFrame.CanvasPosition.Y

			if
				y <= 0
				and ref6.current > 0
				and AppNavBar.getScrollAwayEnabled()
				and AppNavBar.VisibilityControl.isEnabled()
			then
				AppNavBar.VisibilityControl.show()
			end
			if not onScrollDirectionChanged then
				ref6.current = math.max(y, 0)
				return
			end
		end
		if not onScrollDirectionChanged then
			return
		end

		local y = scrollingFrame.CanvasPosition.Y

		if y < 0 then
			return
		end
		if y == ref6.current then
			return
		end

		local current
		if y > ref6.current then
			current = ScrollMovementDirection.Forward
		else
			current = ScrollMovementDirection.Backward
		end
		if current ~= ref7.current then
			onScrollDirectionChanged(current)
			ref7.current = current
		end
		ref6.current = y
	end, { callback, props.onScrollDirectionChanged })

	local value = React.useMemo(
		function()
			return {
				scrollViewPositionChangedSignal = ref4.current,
				verticalScrollingFrameRef = scrollingFrameRef,
			}
		end,
		{
			ref4,
			ref2,
			scrollingFrameRef,
		}
	)

	local gapBetweenFeedItems = props.gapBetweenFeedItems or tokens.Gap.Large

	local samePoolFeedItemGap =
		if FFlagSduiSamePoolFeedItemSpacing then props.samePoolFeedItemGap or tokens.Gap.Large else nil

	local extraLocalProps = React.useMemo(
		function()
			return {
				scrollViewPositionChangedSignal = ref4.current,
				verticalScrollingFrameRef = scrollingFrameRef,
				refreshSignal = if FFlagLuaAppSduiHomeFriendCarousel then ref5.current else nil,
			}
		end,
		{
			ref4,
			scrollingFrameRef,
		}
	)
	local state
	if defineFastFlag then
		local setState
		state, setState = React.useState(false)
		React.useEffect(function()
			if not props.enableBackToTop then
				return
			end
			local current = scrollingFrameRef.current
			if not current then
				return
			end

			local function updateIsScrollable() -- 1 equivalent call inferred from this helper
				local y = current.AbsoluteWindowSize.Y
				local y2 = current.AbsoluteCanvasSize.Y

				if y < 0 then
					return
				end
				if y2 < 0 then
					return
				end
				setState(y < y2)
			end

			local connections = {
				current:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(updateIsScrollable),
				current:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(updateIsScrollable),
			}
			updateIsScrollable() -- inferred equivalent call

			return function()
				for _, connection in connections do
					connection:Disconnect()
				end
			end
		end, { scrollingFrameRef, props.enableBackToTop })
	end
	if FFlagSduiVerticalFeedScrollTelemetry then
		React.useEffect(function()
			local scrollPerformanceIntervalName = props.scrollPerformanceIntervalName
			local current = scrollingFrameRef.current
			if scrollPerformanceIntervalName == nil or current == nil then
				return
			end
			local scrollIntervalPerformanceTracker = createScrollIntervalPerformanceTracker(
				scrollPerformanceIntervalName,
				current
			)
			local canvasPositionChangedConnection = current:GetPropertyChangedSignal("CanvasPosition")
				:Connect(scrollIntervalPerformanceTracker.onScrollTick)
			return function()
				canvasPositionChangedConnection:Disconnect()
				scrollIntervalPerformanceTracker.cleanup()
			end
		end, { scrollingFrameRef, props.scrollPerformanceIntervalName })
	end
	React.useEffect(
		function()
			if not props.scrollingFrameRef or not props.scrollingFrameRef.current then
				return nil
			end

			local current = props.scrollingFrameRef.current
			ref6.current = current.CanvasPosition.Y

			local connections = {
				current:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
					callback3(current)
				end),
				current:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(callback),
			}

			return function()
				for _, connection in connections do
					connection:Disconnect()
				end
			end
		end,
		{
			props.scrollingFrameRef,
			callback,
			callback3,
		}
	)

	useAnimateScrollViewToSelection(
		if props.scrollToSelectionAnimationManagedByParent then nil else scrollingFrameRef,
		0.4,
		if FFlagLuaAppMediaGalleryGamepadSupport then props.scrollToSelectionRevealOnly else nil
	)
	local flag2 = useLastInputMode() ~= "Cursor"

	local thresholdFromEnd = props.thresholdFromEnd or 600

	local viewportVideoAutoplayController
	if videoPlaybackContext then
		viewportVideoAutoplayController = videoPlaybackContext.viewportVideoAutoplayController
	end

	local onScrollStart, onScrollSettled = useFeedVideoScrollCallbacks(viewportVideoAutoplayController)

	local maxConfigs, v = useProgressiveRowCapWithScroll(
		configs,
		props.initialNumToRender,
		props.progressiveFillRate,
		props.progressiveFillIntervalMs,
		props.progressiveFillOnScroll,
		scrollingFrameRef,
		ref3,
		defineFastInt4
	)

	useVerticalScrolledToEndThreshold(
		scrollingFrameRef,
		thresholdFromEnd,
		if v then nil else props.onScrollToEnd
	)

	local content = React.useMemo(
		function()
			if configs == nil then
				return nil
			end

			local feedItems2 = if FFlagSduiOptionSelectorFeed then feedItems else configs
			local pageBottomPadding = props.pageBottomPadding or SduiVerticalFeedRules.DEFAULT_BOTTOM_PADDING
			local sduiFeedChilds = {
				BottomSpacer = if defineFastFlag and props.enableBackToTop and state
					then React.createElement("Frame", {
						Size = UDim2.new(1, 0, 0, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						BackgroundTransparency = 1,
						LayoutOrder = 1_000_000,
					}, {
						Layout = React.createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Vertical,
							SortOrder = Enum.SortOrder.LayoutOrder,
							Padding = UDim.new(0, 0),
						}),
						Spacer = React.createElement("Frame", {
							Size = UDim2.new(1, 0, 0, pageBottomPadding),
							BackgroundTransparency = 1,
							LayoutOrder = 1,
						}),
						BackToTop = React.createElement(BackToTopButton, {
							scrollingFrameRef = scrollingFrameRef,
							pageContext = sduiContext.appPage,
							layoutOrder = 2,
						}),
					})
					else React.createElement("Frame", {
						Size = UDim2.new(1, 0, 0, pageBottomPadding),
						BackgroundTransparency = 1,
						LayoutOrder = 1_000_000,
					}),
				UIListLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, if FFlagSduiIndividualFeedItemSpacing then 0 else gapBetweenFeedItems),
					ref = ref3,
				}),
				StickyGap = if hasStickyItems and gapAfterStickyItems and gapAfterStickyItems > 0
					then React.createElement("Frame", {
						Size = UDim2.new(
							1,
							0,
							0,
							if FFlagSduiIndividualFeedItemSpacing then math.max(gapAfterStickyItems, gapBetweenFeedItems) else math.max(0, gapAfterStickyItems - gapBetweenFeedItems)
						),
						BackgroundTransparency = 1,
						LayoutOrder = 0,
					})
					else nil,

				NoStickyTopMargin = if not hasStickyItems and props.feedTopMargin and props.feedTopMargin > 0
					then React.createElement("Frame", {
						Size = UDim2.new(
							1,
							0,
							0,
							if FFlagSduiIndividualFeedItemSpacing then math.max(props.feedTopMargin, gapBetweenFeedItems) else math.max(0, props.feedTopMargin - gapBetweenFeedItems)
						),
						BackgroundTransparency = 1,
						LayoutOrder = 0,
					})
					else nil,

				PoolStoreLayoutStoreWiring = if sduiContext.configKey ~= nil
					then React.createElement(SduiPoolLayoutStoreWiring, {
						configKey = sduiContext.configKey,
					})
					else nil,

				FeedImpressionsDetector = if impressionsTag and feedItems2
					then React.createElement(SduiFeedImpressionsDetector, {
						sduiContext = sduiContext,
						feedItems = feedItems2,
						parentRef = scrollingFrameRef,
						impressionsTag = impressionsTag,
						scrollViewPositionChangedSignal = ref4.current,
					})
					else nil,
			}

			local sduiFeedChildren = buildSduiFeedChildren({
				configs = configs,
				sduiContext = sduiContext,
				debugName = debugName,
				componentType = "VerticalFeed",
				impressionsTag = if FFlagSduiOptionSelectorFeed then impressionsTag2 else impressionsTag,
				selectionBehaviorLeft = selectionBehaviors,
				selectionBehaviorRight = selectionBehaviorRight,
				extraLocalProps = extraLocalProps,
				selectionOrderBase = if FFlagAppPageShellScrollToTopFocus
					then DiscoveryTypes.Constants.SORT_SELECTION_ORDER_BASE
					else nil,

				defaultFocusRef = if FFlagAppPageShellScrollToTopFocus then props.defaultFocusRef else nil,
				maxConfigs = maxConfigs,
				gapBetweenFeedItems = if FFlagSduiIndividualFeedItemSpacing then gapBetweenFeedItems else nil,
				gapAfterFirstFeedItem = if FFlagSduiIndividualFeedItemSpacing then props.gapAfterFirstFeedItem else nil,
				samePoolFeedItemGap = if FFlagSduiSamePoolFeedItemSpacing then samePoolFeedItemGap else nil,
			})
			for k, sduiFeedChild in sduiFeedChildren do
				sduiFeedChilds[k] = sduiFeedChild
			end
			return sduiFeedChilds
		end,
		{
			configs,
			if FFlagSduiOptionSelectorFeed then feedItems else nil,
			debugName,
			ref2,
			ref4,
			sduiContext,
			analyticsContext,
			gapBetweenFeedItems,
			if FFlagSduiIndividualFeedItemSpacing then props.gapAfterFirstFeedItem else nil,
			if FFlagSduiSamePoolFeedItemSpacing then samePoolFeedItemGap else nil,
			impressionsTag,
			if FFlagSduiOptionSelectorFeed then impressionsTag2 else nil,
			selectionBehaviors,
			selectionBehaviorRight,
			hasStickyItems,
			gapAfterStickyItems,
			props.feedTopMargin,
			extraLocalProps,
			flag,
			props.pageBottomPadding,
			if defineFastFlag then props.enableBackToTop else nil,
			if defineFastFlag then state else nil,
			scrollingFrameRef,
			maxConfigs,
			if FFlagAppPageShellScrollToTopFocus then props.defaultFocusRef else nil,
		}
	)

	if value then
		content = React.createElement(SduiFeedContext.Provider, { value = value }, content)
	end
	if not FFlagSduiPageCanvasCollectionLayout or not props.disableCollectionLayoutStoreProvider then
		content = React.createElement(CollectionLayoutStoreProvider, { container = container }, content)
	end

	local tag = { ["size-full-0 auto-y"] = true }
	if flag then
		tag[contentTag] = true
	end

	content = React.createElement(View, {
		tag = tag,
		LayoutOrder = props.layoutOrder,
		ref = setContainer,
	}, content)

	local content2 = React.createElement(React.Fragment, nil, {
		Content = content,
		ViewportVideoAutoplaySync = if viewportVideoAutoplayController
			then React.createElement(ViewportVideoAutoplaySync, {
				viewportAutoplayController = viewportVideoAutoplayController,
				scrollingFrameRef = scrollingFrameRef,
			})
			else nil,

		ScrollDetector = if viewportVideoAutoplayController
			then React.createElement(ScrollDetector, {
				scrollingFrameRef = scrollingFrameRef,
				onScrollStart = onScrollStart,
				onScrollSettled = onScrollSettled,
			})
			else nil,
	})

	if props.scrollingFrameRef ~= nil then
		return content2
	end

	local scroll = React.createElement("ScrollingFrame", {
		LayoutOrder = 3,
		ref = ref2,
		[React.Change.CanvasPosition] = callback3,
		[React.Change.CanvasSize] = callback,
		BackgroundColor3 =
			if props.backgroundStyle then props.backgroundStyle.Color3 else tokens.Color.Surface.Surface_0.Color3,
		BackgroundTransparency = if props.backgroundStyle then props.backgroundStyle.Transparency else nil,
		Size = UDim2.fromScale(1, 0),
		CanvasSize = UDim2.new(1, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		ScrollBarThickness = scrollBarThickness,
		ElasticBehavior = Enum.ElasticBehavior.Always,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Selectable = false,
		ScrollingEnabled = not flag2,
		ClipsDescendants = false,
	}, {
		FlexFill = React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }),
		Content = content2,
	})
	return React.createElement(View, {
		tag = "size-full",
		LayoutOrder = props.layoutOrder,
		layout = {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
		},
	}, {
		Sticky = if hasStickyItems
			then React.createElement(SduiStickyHeader, {
				stickyItems = props.stickyItems,
				sduiContext = sduiContext,
				debugName = `{debugName}.StickyHeader`,
				contentTag = stickyContentTag,
				backgroundStyle = stickyBackgroundStyle,
				paddingTop = stickyPaddingTop,
				paddingBottom = stickyPaddingBottom,
				gapBetweenItems = gapBetweenStickyItems,
				zIndex = 2,
				extraLocalProps = extraLocalProps,
				impressionsTag = impressionsTag,
				selectionBehaviorLeft = selectionBehaviors,
				selectionBehaviorRight = selectionBehaviorRight,
			})
			else nil,

		RefreshSpinner = if hasOnRefresh
			then React.createElement(PullToRefreshSpinner, {
				LayoutOrder = 2,
				onRefresh = if FFlagLuaAppSduiHomeFriendCarousel then callback2 else props.onRefresh,
				scrollingFrameRef = ref2,
				appEventName = sduiContext.appPage,
			})
			else nil,

		Scroll = scroll,
	})
end

return React.memo(SduiVerticalFeed)