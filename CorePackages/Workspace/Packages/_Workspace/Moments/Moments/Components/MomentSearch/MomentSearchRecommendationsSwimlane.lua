local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local CollectionViews = require(parent.CollectionViews)
local Foundation = require(parent.Foundation)
local React = require(parent.React)

local usePreferredInput = require(Moments.Hooks.usePreferredInput)

local ScrollView = Foundation.ScrollView
local View = Foundation.View
local Enums = Foundation.Enums
local CarouselScrollButtons = CollectionViews.CarouselScrollButtons

local function updateScrollAvailability(current): (boolean, boolean) -- 1 equivalent call inferred from this helper
	local dx = math.max(0, current.AbsoluteCanvasSize.X - current.AbsoluteWindowSize.X)
	local flag = current.CanvasPosition.X > 1
	local flag2 = dx > 1 and current.CanvasPosition.X < dx - 1
	return flag, flag2
end

local function MomentSearchRecommendationsSwimlane(props)
	local tokens = Foundation.Hooks.useTokens()
	local preferredInput = usePreferredInput()
	local isKeyboardAndMouse = preferredInput == Enum.PreferredInput.KeyboardAndMouse
	local ref = React.useRef(nil)
	local leftScrollingEnabled, setLeftScrollingEnabled = React.useState(false)
	local rightScrollingEnabled, setRightScrollingEnabled = React.useState(false)

	local callback = React.useCallback(function()
		local current = ref.current
		if not isKeyboardAndMouse or current == nil then
			setLeftScrollingEnabled(false)
			setRightScrollingEnabled(false)
			return
		end
		local v, v2 = updateScrollAvailability(current) -- inferred equivalent call
		setLeftScrollingEnabled(v)
		setRightScrollingEnabled(v2)
	end, { isKeyboardAndMouse })

	local handleScrollLeft = React.useCallback(function()
		local current = ref.current
		if current == nil then
			return
		end
		local clamped = math.max(1, current.AbsoluteWindowSize.X * 0.85)
		current.CanvasPosition = Vector2.new(math.max(0, current.CanvasPosition.X - clamped), current.CanvasPosition.Y)
		callback()
	end, { callback })

	local handleScrollRight = React.useCallback(function()
		local current = ref.current
		if current == nil then
			return
		end
		local clamped = math.max(1, current.AbsoluteWindowSize.X * 0.85)
		local dx = math.max(0, current.AbsoluteCanvasSize.X - current.AbsoluteWindowSize.X)
		current.CanvasPosition = Vector2.new(
			math.min(dx, current.CanvasPosition.X + clamped),
			current.CanvasPosition.Y
		)
		callback()
	end, { callback })

	React.useEffect(function()
		callback()
	end, { callback, props.children })

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.new(1, 0, 0, 200),
		testId = "--moments-search-recommended-swimlane",
	}, {
		Scroll = React.createElement(ScrollView, {
			tag = "size-full",

			scrollingFrameRef = ref,
			onAbsoluteSizeChanged = function(_)
				callback()
			end,
			onAbsoluteCanvasSizeChanged = function(_)
				callback()
			end,
			onCanvasPositionChanged = function(_)
				callback()
			end,
			layout = {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = props.gap,
				SortOrder = Enum.SortOrder.LayoutOrder,
			},
			scroll = {
				AutomaticCanvasSize = Enum.AutomaticSize.X,
				CanvasSize = UDim2.new(),
				ScrollingDirection = Enum.ScrollingDirection.X,
				scrollBarVisibility = Enums.Visibility.None,
			},
		}, props.children),
		ScrollButtons = if isKeyboardAndMouse
			then React.createElement(CarouselScrollButtons, {
				handleScrollLeft = handleScrollLeft,
				handleScrollRight = handleScrollRight,
				leftScrollingEnabled = leftScrollingEnabled,
				rightScrollingEnabled = rightScrollingEnabled,
				ZIndex = 10,
				Size = UDim2.fromScale(1, 1),
				buttonOffsetFromEdge = tokens.Size.Size_200,
			})
			else nil,
	})
end

return MomentSearchRecommendationsSwimlane