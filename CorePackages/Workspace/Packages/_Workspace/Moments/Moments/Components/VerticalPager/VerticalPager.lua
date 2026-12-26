local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local Constants = require(script.Parent.Constants)
local Types = require(script.Parent.Types)
local snapMath = require(script.Parent.snapMath)
local usePagerController = require(script.Parent.usePagerController)
local usePagerInputNavigation = require(script.Parent.usePagerInputNavigation)
local useTouchScrollEnabled = require(Moments.Hooks.useTouchScrollEnabled)
local FFlagMomentsFeedSwipeSensitivityConfig = require(Moments.Flags.FFlagMomentsFeedSwipeSensitivityConfig)
local FIntMomentsFeedSnapSensitivityMilli = require(Moments.Flags.FIntMomentsFeedSnapSensitivityMilli)
local FIntMomentsFeedAnimationSpeed = require(Moments.Flags.FIntMomentsFeedAnimationSpeed)

local VerticalPagerContext = require(script.Parent.VerticalPagerContext)
local verticalPagerContext = VerticalPagerContext.VerticalPagerContext
local PagerItemContext = VerticalPagerContext.PagerItemContext

local function PagerItemProviderInner(props)
	local index = props.index
	local getActiveIndex = props.getActiveIndex

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return getActiveIndex(p) == index
		end)
	end, { getActiveIndex, index })

	local computed2 = React.useMemo(function()
		return Signals.createComputed(function(p)
			return math.abs(getActiveIndex(p) - index) <= 1
		end)
	end, { getActiveIndex, index })

	local value = React.useMemo(function()
		return {
			index = index,
			item = props.item,
			getIsActive = computed,
			getIsVisible = computed2,
		}
	end, { index, props.item, computed, computed2 })

	return React.createElement(PagerItemContext.Provider, { value = value }, {
		Item = React.createElement("Frame", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, snapMath.offsetForIndex(index, props.stride)),
			Size = UDim2.new(1, 0, 0, props.itemHeight),
		}, {
			Content = props.renderItem(props.item, index),
		}),
	})
end

local memo = React.memo(PagerItemProviderInner)

local function VerticalPager(props)
	local store = props.store
	local renderItem = props.renderItem
	local keyExtractor = props.keyExtractor
	local analytics = props.analytics
	local tuning = props.tuning or {}

	local v = Constants.DEFAULT_SNAP_SENSITIVITY
	local v2 = Constants.DEFAULT_ANIMATION_SPEED
	if FFlagMomentsFeedSwipeSensitivityConfig then
		v = FIntMomentsFeedSnapSensitivityMilli / 1000
		v2 = FIntMomentsFeedAnimationSpeed
	end
	local snapSensitivity = tuning.snapSensitivity or v
	local animationSpeed = tuning.animationSpeed or v2
	local overscan = tuning.overscan or Constants.DEFAULT_OVERSCAN
	local onEndReached = props.onEndReached
	local endReachedThreshold = tuning.endReachedThreshold or Constants.DEFAULT_END_REACHED_THRESHOLD
	local v3 = props.active == nil or props.active
	local gap = tuning.gap or 0
	local initialIndex = props.initialIndex

	local keyboardNavigation = tuning.keyboardNavigation or "global"

	local function keyOf(p, p2: number) -- 2 equivalent calls inferred from this helper
		return if keyExtractor ~= nil then keyExtractor(p, p2) else tostring(p2)
	end

	local scrollingFrame, setScrollingFrame = React.useState(nil)
	local itemHeight, setItemHeight = React.useState(0)

	local ref = React.useRef(nil)

	local ref2 = React.useRef({})

	local ref3 = React.useCallback(function(guiObject)
		setScrollingFrame(guiObject)
		if guiObject then
			setItemHeight(guiObject.AbsoluteSize.Y)
		end
	end, {})

	local callback = React.useCallback(function(guiObject)
		setItemHeight(guiObject.AbsoluteSize.Y)
	end, {})

	local nativeScrollEnabled = useTouchScrollEnabled()

	local pagerController = usePagerController({
		scrollingFrame = scrollingFrame,
		store = store,
		itemHeight = itemHeight,
		gap = gap,
		snapSensitivity = snapSensitivity,
		animationSpeed = animationSpeed,
		active = v3,
		nativeScrollEnabled = nativeScrollEnabled,
		analytics = analytics,
	})

	local ref4 = usePagerInputNavigation({
		active = v3,
		keyboardNavigation = keyboardNavigation,
		goNext = pagerController.next,
		goPrevious = pagerController.previous,
	})

	local signalState = SignalsReact.useSignalState(store.getCount)
	local current = SignalsReact.useSignalState(store.getItems)
	local signalState2 = SignalsReact.useSignalState(pagerController.getActiveIndex)

	React.useEffect(function()
		if onEndReached == nil or signalState <= 0 then
			return
		end
		if signalState2 >= signalState - endReachedThreshold and ref.current ~= current then
			ref.current = current
			onEndReached()
		end
	end, { signalState2, signalState, current, endReachedThreshold, onEndReached })

	React.useEffect(function()
		local onItemImpression = if analytics ~= nil then analytics.onItemImpression else nil
		if onItemImpression == nil or signalState <= 0 then
			return
		end
		local entry = current[signalState2]
		if entry == nil then
			return
		end
		local key = keyOf(entry, signalState2) -- inferred equivalent call
		if ref2.current[key] then
			return
		end
		ref2.current[key] = true
		onItemImpression(signalState2, entry)
	end, { signalState2, signalState, current, analytics, keyExtractor })

	local value = React.useMemo(function()
		return {
			store = store,
			getActiveIndex = pagerController.getActiveIndex,
			getScrollState = pagerController.getScrollState,
			scrollToIndex = pagerController.scrollToIndex,
			next = pagerController.next,
			previous = pagerController.previous,
			removeItem = pagerController.removeItem,
			analytics = analytics,
		}
	end, { store, pagerController, analytics })

	local ref5 = React.useRef(false)
	React.useEffect(function()
		if ref5.current then
			return
		end
		if initialIndex == nil then
			ref5.current = true
			return
		end
		if signalState < initialIndex then
			return
		end
		ref5.current = true
		if initialIndex ~= store.getCurrentIndex(false) then
			store.goToItem(initialIndex)
		end
	end, { initialIndex, signalState, store.getCurrentIndex, store.goToItem })

	React.useImperativeHandle(props.controllerRef, function()
		return pagerController
	end, { pagerController })

	local stride = itemHeight + gap
	local yOffset = if itemHeight > 0 and signalState > 0 then (signalState - 1) * stride + itemHeight else 0

	local children = {}
	if itemHeight > 0 and signalState > 0 then
		local visibleWindow = snapMath.getVisibleWindow(signalState2, overscan, signalState)
		for i = visibleWindow.startIndex, visibleWindow.endIndex do
			local item = current[i]
			if item ~= nil then
				table.insert(
					children,
					React.createElement(memo, {
						key = keyOf(item, i), -- inferred equivalent call
						index = i,
						item = item,
						itemHeight = itemHeight,
						stride = stride,
						getActiveIndex = pagerController.getActiveIndex,
						renderItem = renderItem,
					})
				)
			end
		end
	end

	return React.createElement(verticalPagerContext.Provider, { value = value }, {
		Container = React.createElement("Frame", {
			Active = v3,
			AnchorPoint = props.AnchorPoint,
			BackgroundTransparency = 1,
			LayoutOrder = props.LayoutOrder,
			Position = props.Position,
			Selectable = v3,
			SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
			SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
			SelectionGroup = true,
			Size = props.Size or UDim2.fromScale(1, 1),
			ZIndex = props.ZIndex,
			ref = ref4,
		}, {
			Scroller = React.createElement("ScrollingFrame", {
				AutomaticCanvasSize = Enum.AutomaticSize.None,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				CanvasSize = UDim2.new(1, 0, 0, yOffset),
				ClipsDescendants = true,
				ScrollBarThickness = 0,
				ScrollingDirection = Enum.ScrollingDirection.Y,

				ScrollingEnabled = v3 and signalState > 1 and nativeScrollEnabled,

				Selectable = false,
				Size = UDim2.fromScale(1, 1),
				ref = ref3,
				[React.Change.AbsoluteSize] = callback,
			}, children),
		}),
	})
end

return VerticalPager