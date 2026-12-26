local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local GuiService = game:GetService("GuiService")

local React = require(parent.React)
local AppCommonLib = require(parent.AppCommonLib)
local Foundation = require(parent.Foundation)
local Responsive = require(parent.Responsive)
local SduiCompat = require(parent.SduiCompat)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SnapScroll = require(parent.SnapScroll)

local findAnalyticsField = SduiCoreSystem.findAnalyticsField
local getSduiComponentWrapper = SduiCoreSystem.getSduiComponentWrapper
local SduiBuilder = SduiCoreSystem.SduiBuilder
local SduiErrors = SduiCoreSystem.SduiErrors
local FFlagSnapScrollOnSnapStart = SnapScroll.FFlagSnapScrollOnSnapStart
local useSnapScroll = SnapScroll.useSnapScroll
local FFlagSnapScrollInputModeSwitchFix = SnapScroll.FFlagSnapScrollInputModeSwitchFix
local FFlagSnapScrollFocusNavInput = SnapScroll.FFlagSnapScrollFocusNavInput
local usePreferences = Foundation.Hooks.usePreferences
local useTokens = Foundation.Hooks.useTokens

local useSnappingFeedFocusPaging = require(SduiSharedContent.Components.useSnappingFeedFocusPaging).useSnappingFeedFocusPaging
local SduiFeedContext = require(parent.SduiSharedUtilities).SduiFeedContext
local useSnappingFeedImpressions = require(SduiSharedContent.Components.useSnappingFeedImpressions)
local FIntSduiSnappingFeedDragDistancePercent = require(SduiSharedContent.Flags.FIntSduiSnappingFeedDragDistancePercent)
local FIntSduiSnappingFeedFlickVelocity = require(SduiSharedContent.Flags.FIntSduiSnappingFeedFlickVelocity)

local v = table.freeze({})
local v2 = table.freeze({})

local releaseConfig = table.freeze({
	flickVelocity = math.max(FIntSduiSnappingFeedFlickVelocity, 1),
	distanceFraction = math.max(FIntSduiSnappingFeedDragDistancePercent, 1) / 100,
})

local function SnappingFeedPage(props)
	local index = props.index
	local registerPage = props.registerPage
	local ref = React.useCallback(function(p)
		registerPage(index, p)
	end, { index, registerPage })

	local sduiComponentWrapper = getSduiComponentWrapper(props.config)

	return React.createElement(
		"Frame",
		{
			ref = ref,
			Size = UDim2.new(1, 0, 0, props.pageHeight),
			Position = UDim2.fromOffset(0, (index - 1) * (props.pageHeight + props.gap)),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			SelectionGroup = true,
			SelectionBehaviorUp =
				if FFlagSnapScrollFocusNavInput and props.stopsFocusAtTop then Enum.SelectionBehavior.Stop else nil,

			SelectionBehaviorDown =
				if FFlagSnapScrollFocusNavInput and props.stopsFocusAtBottom then Enum.SelectionBehavior.Stop else nil,
		},
		{
			Item = React.createElement(sduiComponentWrapper, {
				debugName = `{props.debugName}.Page_{index}`,
				componentConfig = props.config,
				sduiContext = props.sduiContext,
				localAnalyticsData = {
					feedItemPosition = index,
					itemComponentType = props.componentType,
					componentType = props.componentType,
					collectionPosition = index,
				},
				extraLocalProps = { index = index },
			}),
		}
	)
end

local function SduiSnappingFeed(props)
	local sduiContext = props.sduiContext
	local feedItems = props.feedItems or v
	local debugName = props.debugName or "SnappingFeed"

	local gapBetweenFeedItems = math.max(props.gapBetweenFeedItems or 0, 0)
	local tokens = useTokens()

	local scrollingFrame, setScrollingFrame = React.useState(nil)
	local ref = React.useRef(nil)
	local pageHeight, setPageHeight = React.useState(0)

	local callback = React.useCallback(function(current)
		ref.current = current
		setScrollingFrame(current)
		if current then
			setPageHeight(current.AbsoluteSize.Y)
		end
	end, {})

	local callback2 = React.useCallback(function(guiObject)
		setPageHeight(guiObject.AbsoluteSize.Y)
	end, {})

	local ref2 = React.useRef(nil)
	if ref2.current == nil then
		ref2.current = AppCommonLib.Signal.new()
	end
	local current = ref2.current
	local callback3 = React.useCallback(function()
		current:fire()
	end, { current })

	local preferredInput = Responsive.usePreferredInput()
	local isTouch = preferredInput == Responsive.Input.Touch
	local reducedMotion = usePreferences().reducedMotion

	local onActiveItemChanged = props.onActiveItemChanged
	local onActiveIndexChanged = React.useCallback(function(activeIndex: number)
		if onActiveItemChanged then
			local v = { activeIndex = activeIndex }
			onActiveItemChanged(nil, nil, v)
		end
	end, { onActiveItemChanged })

	local count = #feedItems

	local onSnapStart
	if FFlagSnapScrollOnSnapStart then
		onSnapStart = useSnappingFeedImpressions({
			sduiContext = sduiContext,
			feedItems = feedItems,
			scrollingFrame = scrollingFrame,
		})
	end

	local snapScroll = useSnapScroll({
		scrollingFrame = scrollingFrame,
		count = count,
		distanceBetweenItemStarts = if pageHeight > 0 then pageHeight + gapBetweenFeedItems else 0,
		initialIndex = props.initialIndex,
		nativeScrollEnabled = isTouch,
		nativeScrollFollowsTouch = if FFlagSnapScrollInputModeSwitchFix then true else nil,
		animated = not reducedMotion,
		releaseConfig = releaseConfig,
		onActiveIndexChanged = onActiveIndexChanged,
		onSnapStart = onSnapStart,
	})
	local scrollToIndex = snapScroll.scrollToIndex

	local ref3 = React.useRef({})
	local registerPage = React.useCallback(function(key: number, p)
		if p then
			ref3.current[key] = p
		else
			ref3.current[key] = nil
		end
	end, {})

	local snappingFeedFocusPaging
	if FFlagSnapScrollFocusNavInput then
		local scrollingFrameRef = React.useCallback(function(scrollingFrame)
			callback(if scrollingFrame and scrollingFrame:IsA("ScrollingFrame") then scrollingFrame else nil)
		end, { callback })

		snappingFeedFocusPaging = useSnappingFeedFocusPaging({
			pageFramesRef = ref3,
			getDisplayedIndex = snapScroll.getTargetIndex or snapScroll.getActiveIndex,
			scrollToIndex = scrollToIndex,
			scrollingFrameRef = scrollingFrameRef,
		})
	end

	if not FFlagSnapScrollFocusNavInput then
		React.useEffect(function()
			local function onSelectionChanged(instance)
				if instance == nil then
					return
				end
				for k, ancestor in ref3.current do
					if instance == ancestor or instance:IsDescendantOf(ancestor) then
						scrollToIndex(k)
						return
					end
				end
			end

			local selectedObjectChangedConnection = GuiService:GetPropertyChangedSignal("SelectedObject")
				:Connect(function()
					onSelectionChanged(GuiService.SelectedObject)
				end)
			local selectedCoreObjectChangedConnection = GuiService:GetPropertyChangedSignal("SelectedCoreObject")
				:Connect(function()
					onSelectionChanged(GuiService.SelectedCoreObject)
				end)
			return function()
				selectedObjectChangedConnection:Disconnect()
				selectedCoreObjectChangedConnection:Disconnect()
			end
		end, { scrollToIndex })
	end

	local v3
	local foundKey
	if FFlagSnapScrollFocusNavInput and pageHeight > 0 then
		for k, feedItem in feedItems do
			if
				findAnalyticsField("componentType", feedItem.analyticsData or v2)
				or SduiBuilder.getComponentType(feedItem, sduiContext)
			then
				v3 = v3 or k
				foundKey = k
			end
		end
	end

	local children = {}
	if pageHeight > 0 then
		for index, config in feedItems do
			local analyticsField = findAnalyticsField("componentType", config.analyticsData or v2)
				or SduiBuilder.getComponentType(config, sduiContext)

			if analyticsField then
				children[`Page_{index}_{analyticsField}`] = React.createElement(SnappingFeedPage, {
					config = config,
					componentType = analyticsField,
					index = index,
					stopsFocusAtTop = if FFlagSnapScrollFocusNavInput then index ~= v3 else nil,
					stopsFocusAtBottom = if FFlagSnapScrollFocusNavInput then index ~= foundKey else nil,
					pageHeight = pageHeight,
					gap = gapBetweenFeedItems,
					sduiContext = sduiContext,
					debugName = debugName,
					registerPage = registerPage,
				})
			else
				sduiContext.dependencies.logger.reportError(SduiErrors.SduiErrorType.NilComponentType, {
					componentType = "SnappingFeed",
					name = debugName,
					message = `Nil componentType in SnappingFeed at index {index}`,
				}, sduiContext.appPage)
			end
		end
	end

	local backgroundStyle = props.backgroundStyle or tokens.Color.Surface.Surface_0
	local yOffset = if count > 0 then count * pageHeight + (count - 1) * gapBetweenFeedItems else 0

	local value = React.useMemo(function()
		return {
			scrollViewPositionChangedSignal = current,
			verticalScrollingFrameRef = ref,
		}
	end, { current })

	return React.createElement(SduiFeedContext.Provider, { value = value }, {
		Scroll = React.createElement("ScrollingFrame", {
			ref = if FFlagSnapScrollFocusNavInput then snappingFeedFocusPaging else callback,
			LayoutOrder = props.layoutOrder,
			Size = UDim2.fromScale(1, 1),
			CanvasSize = UDim2.fromOffset(0, yOffset),
			BackgroundColor3 = backgroundStyle.Color3,
			BackgroundTransparency = backgroundStyle.Transparency,
			BorderSizePixel = 0,
			ScrollBarThickness = 0,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ScrollingEnabled = isTouch,
			ElasticBehavior = Enum.ElasticBehavior.Never,
			Selectable = false,
			[React.Change.AbsoluteSize] = callback2,
			[React.Change.CanvasPosition] = callback3,
		}, children),
	})
end

return React.memo(SduiSnappingFeed)