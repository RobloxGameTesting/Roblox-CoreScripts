local UserGameSettings = UserSettings():GetService("UserGameSettings")
local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent

local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local FFlagAXVirtualizedFeedVerticalPadding = require(parent.SharedFlags).FFlagAXVirtualizedFeedVerticalPadding

local FFlagAXSduiFeedBackToTopAndNavClearance = require(parent.AvatarExperienceFlags).FFlagAXSduiFeedBackToTopAndNavClearance

local FFlagAXSduiFeedSkipScrollWithoutContent = require(parent.AvatarExperienceFlags).FFlagAXSduiFeedSkipScrollWithoutContent
local FFlagAXFixVirtualizedFeedUpdateDepth = require(script.Parent.FFlagAXFixVirtualizedFeedUpdateDepth)
local Foundation = require(parent.Foundation)
local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local View = Foundation.View
local Loading = Foundation.Loading
local IconSize = Foundation.Enums.IconSize
local VirtualizedList = require(parent.VirtualizedList)
local FlatList = VirtualizedList.FlatList
local ScrollView = VirtualizedList.ScrollView
local isFeedContentScrollable = require(script.Parent.isFeedContentScrollable)
local FFlagAXScrollTelemetryIntegration2 = require(parent.SharedFlags).FFlagAXScrollTelemetryIntegration2
local useFlatListScrollPerformanceTracker = require(script.Parent.useFlatListScrollPerformanceTracker)

local contentContainerStyle = {
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
}

local style = {
	Selectable = false,
	BackgroundTransparency = 1,
	ScrollBarThickness = 0,
	BorderSizePixel = 0,
	ElasticBehavior = Enum.ElasticBehavior.Always,
	ClipsDescendants = false,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}

local v = { backToTop = "Feature.GamePage.Action.BackToTop" }

local function getNativeScrollingFrameRef(ref) -- 1 equivalent call inferred from this helper
	if ref.current ~= nil then
		local nativeScrollRef = ref.current:getNativeScrollRef()
		if nativeScrollRef ~= nil then
			return nativeScrollRef._nativeRef
		end
	end
	return nil
end

local function renderScrollViewSkippingScrollsWithoutContent(p)
	local onScroll = p.onScroll
	local clone = table.clone(p)
	function clone.onScroll(instance)
		if onScroll ~= nil and instance:GetChildren()[1] ~= nil then
			onScroll(instance)
		end
	end
	return React.createElement(ScrollView, clone)
end

local function VirtualizedFeedBackToTopButton(props)
	local localization = useLocalization(v)

	return React.createElement(Button, {
		text = props.text or localization.backToTop,
		variant = ButtonVariant.Link,
		onActivated = props.onActivated,
	})
end

local tag = FFlagAXSduiFeedBackToTopAndNavClearance
	and "row align-x-center align-y-center size-full-0 auto-y padding-xlarge"
	or "row align-y-center align-x-center padding-xlarge"

local function VirtualizedFeedFooterLayout(props)
	return React.createElement(View, { tag = tag }, props.children)
end

local function createFooterComponent(p) -- 3 equivalent calls inferred from this helper
	if p.shouldWrap then
		return (React.createElement(VirtualizedFeedFooterLayout, {}, p.footerContent))
	end
	return p.footerContent
end

local function VirtualizedFeed(props, ref)
	local horizontalPadding = props.horizontalPadding or 0
	local verticalPadding = FFlagAXVirtualizedFeedVerticalPadding and props.verticalPadding or 0
	local shouldWrapFooter = props.shouldWrapFooter ~= false
	local ref2 = React.useRef(nil)

	local ref3 = React.useCallback(function(current)
		ref2.current = current
		local flatListRef = props.flatListRef
		if flatListRef then
			if typeof(flatListRef) == "function" then
				flatListRef(current)
			elseif typeof(flatListRef) == "table" then
				flatListRef.current = current
			end
		end
	end, { props.flatListRef })

	if FFlagAXScrollTelemetryIntegration2 then
		useFlatListScrollPerformanceTracker(props.scrollPerformanceIntervalName, ref2)
	end

	local state, setState = React.useState(false)

	local state2

	local state3
	local setState2
	local result
	local callback
	if FFlagAXSduiFeedBackToTopAndNavClearance and not FFlagAXFixVirtualizedFeedUpdateDepth then
		local setState3
		state2, setState3 = React.useState(0)
		state3, setState2 = React.useState(0)
		result = React.useCallback(function(_: number, p: number)
			setState3(p)
		end, {})
	end

	if FFlagAXSduiFeedBackToTopAndNavClearance and FFlagAXFixVirtualizedFeedUpdateDepth then
		local ref4 = React.useRef(0)
		local ref5 = React.useRef(0)
		local callback2 = React.useCallback(function()
			setState(isFeedContentScrollable(ref4.current, ref5.current, verticalPadding))
		end, { verticalPadding })
		result = React.useCallback(function(_: number, current: number)
			ref4.current = current
			callback2()
		end, { callback2 })
		callback = React.useCallback(function(current: number)
			ref5.current = current
			callback2()
		end, { callback2 })
	end

	local onActivated = React.useCallback(function()
		if ref2.current then
			ref2.current:scrollToOffset({
				offset = 0,
				animated = not UserGameSettings.ReducedMotion,
			})
		end
	end, {})

	if not FFlagAXSduiFeedBackToTopAndNavClearance then
		local nativeScrollingFrameRef = getNativeScrollingFrameRef(ref2) -- inferred equivalent call
		React.useEffect(function()
			local connections = {}

			local function sizeChangeHandler() -- 1 equivalent call inferred from this helper
				if nativeScrollingFrameRef == nil or nativeScrollingFrameRef.current == nil then
					return
				end
				local current = nativeScrollingFrameRef.current
				setState(current.AbsoluteCanvasSize.Y > current.AbsoluteWindowSize.Y)
			end
			if nativeScrollingFrameRef and nativeScrollingFrameRef.current then
				table.insert(
					connections,
					nativeScrollingFrameRef.current
						:GetPropertyChangedSignal("AbsoluteCanvasSize")
						:Connect(sizeChangeHandler)
				)

				table.insert(
					connections,
					nativeScrollingFrameRef.current
						:GetPropertyChangedSignal("AbsoluteWindowSize")
						:Connect(sizeChangeHandler)
				)
				sizeChangeHandler() -- inferred equivalent call
			end

			return function()
				for _, connection in connections do
					connection:Disconnect()
				end
			end
		end, { nativeScrollingFrameRef })
	end

	local listFooterComponent
	if FFlagAXSduiFeedBackToTopAndNavClearance then
		local v
		if FFlagAXFixVirtualizedFeedUpdateDepth then
			v = state
		else
			v = isFeedContentScrollable(state2 or 0, state3 or 0, verticalPadding)
		end
		local isEndOfList = v and props.isEndOfList == true

		local footerContent
		if props.ListFooterComponent then
			footerContent = props.ListFooterComponent
		elseif isEndOfList then
			footerContent = React.createElement(VirtualizedFeedBackToTopButton, {
				text = props.scrollToTopLabel,
				onActivated = onActivated,
			})
		elseif props.isLoading then
			footerContent = React.createElement(Loading, { size = IconSize.Medium })
		end

		local endOfListBottomPadding = props.endOfListBottomPadding or 0
		local padding = React.useMemo(function()
			if endOfListBottomPadding <= 0 then
				return nil
			end
			return {
				bottom = UDim.new(0, endOfListBottomPadding),
			}
		end, { endOfListBottomPadding })

		if padding then
			listFooterComponent = React.createElement(View, {
				tag = "size-full-0 auto-y",
				padding = padding,
			}, {
				FooterContent = if footerContent
					then createFooterComponent({ -- inferred equivalent call
						footerContent = footerContent,
						shouldWrap = shouldWrapFooter,
					})
					else nil,
			})
		elseif footerContent then
			listFooterComponent = createFooterComponent({ -- inferred equivalent call
				footerContent = footerContent,
				shouldWrap = shouldWrapFooter,
			})
		end
	else
		local footerContent
		if props.ListFooterComponent then
			footerContent = props.ListFooterComponent
		elseif props.isEndOfList and state then
			footerContent = React.createElement(VirtualizedFeedBackToTopButton, {
				text = props.scrollToTopLabel,
				onActivated = onActivated,
			})
		elseif props.isLoading then
			footerContent = React.createElement(Loading, { size = IconSize.Medium })
		end

		if footerContent then
			listFooterComponent = createFooterComponent({ -- inferred equivalent call
				footerContent = footerContent,
				shouldWrap = shouldWrapFooter,
			})
		else
			listFooterComponent = nil
		end
	end
	local onScroll = React.useCallback(function(scrollingFrame)
		if props.onScroll then
			props.onScroll(scrollingFrame.CanvasPosition.Y)
		end
	end, { props.onScroll })

	local callback2 = React.useCallback(function(guiObject)
		if props.onContainerWidthChanged then
			props.onContainerWidthChanged(guiObject.AbsoluteSize.X)
		end
		if FFlagAXSduiFeedBackToTopAndNavClearance and setState2 then
			setState2(guiObject.AbsoluteSize.Y)
		end
		if FFlagAXFixVirtualizedFeedUpdateDepth and callback then
			callback(guiObject.AbsoluteSize.Y)
		end
	end, { props.onContainerWidthChanged, callback })

	return React.createElement("Frame", {
		BackgroundColor3 = props.backgroundColor,
		BackgroundTransparency = if props.backgroundTransparency ~= nil
			then props.backgroundTransparency
			elseif props.backgroundColor then 0
			else 1,

		BorderSizePixel = 0,
		Size = props.Size or UDim2.new(1, 0, 1, 0),
		ClipsDescendants = props.clipsDescendants == nil or props.clipsDescendants,
		LayoutOrder = props.LayoutOrder,
		[React.Change.AbsoluteSize] = callback2,
		ref = ref,
	}, {
		UIPadding = if horizontalPadding > 0 or verticalPadding > 0
			then React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, horizontalPadding),
				PaddingRight = UDim.new(0, horizontalPadding),
				PaddingTop = UDim.new(0, verticalPadding),
				PaddingBottom = UDim.new(0, verticalPadding),
			})
			else nil,

		FeedFlatList = React.createElement(FlatList, {
			data = props.data,
			renderItem = props.renderItem,
			windowSize = props.windowSize or 21,
			initialNumToRender = props.initialNumToRender or 8,
			maxToRenderPerBatch = props.maxToRenderPerBatch or 1,
			updateCellsBatchingPeriod = props.updateCellsBatchingPeriod or 30,
			scrollEventThrottle = props.scrollEventThrottle or 0,
			UNSTABLE_forceSiblingLayoutUpdate = true,
			ref = ref3,
			contentContainerStyle = contentContainerStyle,
			style = style,
			onScroll = onScroll,
			onContentSizeChange = if FFlagAXSduiFeedBackToTopAndNavClearance then result else nil,
			onEndReachedThreshold = props.onEndReachedThreshold,
			onEndReached = props.onEndReached,
			showDefaultLoadingIndicators = true,
			ListHeaderComponent = props.ListHeaderComponent,
			ListFooterComponent = listFooterComponent,
			scrollEnabled = props.scrollEnabled,
			renderScrollComponent = if FFlagAXSduiFeedSkipScrollWithoutContent and props.skipScrollWithoutContent
				then renderScrollViewSkippingScrollsWithoutContent
				else nil,
		}),
	})
end

return React.forwardRef(VirtualizedFeed)