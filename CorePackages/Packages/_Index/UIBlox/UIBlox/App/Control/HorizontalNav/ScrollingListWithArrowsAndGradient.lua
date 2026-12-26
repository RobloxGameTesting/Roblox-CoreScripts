local Package = script.Parent.Parent
local parent = Package.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local React = require(parent3.React)

local IntroScroll = require(Package.HorizontalNav.IntroScroll)
local GradientFrame = require(Package.HorizontalNav.GradientFrame)
local ArrowFrame = require(Package.HorizontalNav.ArrowFrame)
local Utils = require(Package.HorizontalNav.Utils)
local useIsMouseAndKeyboard = require(parent2.Utility.useIsMouseAndKeyboard)

local function ScrollingListWithArrowsAndGradient(props)
	local listHeight = props.listHeight
	local childWidgetIndex = props.childWidgetIndex
	local useIntroScroll = props.useIntroScroll
	local canvasWidth = props.canvasWidth or 0

	local isMouseAndKeyboard = useIsMouseAndKeyboard()
	local ref = React.useRef(nil)

	local isVisibleLeft, setIsVisibleLeft = React.useBinding(false)
	local isVisibleRight, setIsVisibleRight = React.useBinding(false)

	local canvasPosition, setCanvasPosition = React.useBinding(Vector2.new(0, 0))

	local callback = React.useCallback(function(p)
		local value = ref:getValue()
		if not value then
			return
		end

		local shouldShowGradientsForScrollingFrame, visible, visible2 = Utils.shouldShowGradientsForScrollingFrame(p)

		value.Visible = shouldShowGradientsForScrollingFrame and (not props.hideGradient or isMouseAndKeyboard)

		local left = value:FindFirstChild("Left")
		local right = value:FindFirstChild("Right")

		if left and right then
			left.Visible = visible
			right.Visible = visible2
		end

		setIsVisibleLeft(visible)
		setIsVisibleRight(visible2)
	end, { ref, setIsVisibleLeft, setIsVisibleRight })

	local callback2 = React.useCallback(function(scrollingFrame)
		callback(scrollingFrame)

		setCanvasPosition(scrollingFrame.CanvasPosition)
	end, { callback, setCanvasPosition })

	React.useEffect(function()
		local value = props.scrollingFrameRef:getValue()
		if value then
			callback(value)
		end
	end)

	return React.createElement(React.Fragment, {}, {
		ScrollingList = React.createElement("ScrollingFrame", {
			ClipsDescendants = props.clipsDescendants,
			Size = UDim2.new(1, 0, 1, 0),
			CanvasSize = UDim2.new(0, canvasWidth, 1, 0),
			CanvasPosition = canvasPosition,
			ScrollBarThickness = 0,
			BackgroundTransparency = 1,
			ElasticBehavior = Enum.ElasticBehavior.Always,
			ScrollingDirection = Enum.ScrollingDirection.X,
			ZIndex = 2,

			[React.Change.AbsoluteSize] = callback,
			[React.Change.CanvasSize] = callback,
			[React.Change.CanvasPosition] = callback2,
			ref = props.scrollingFrameRef,
		}, props.getScollingListContent()),

		GradientFrame = React.createElement(GradientFrame, {
			height = listHeight,
			frameRef = ref,
			ZIndex = 3,
		}),

		ArrowFrame = isMouseAndKeyboard and React.createElement(ArrowFrame, {
			isVisibleLeft = isVisibleLeft,
			isVisibleRight = isVisibleRight,
			defaultUseProps = {
				scrollingFrameRef = props.scrollingFrameRef,
				buttonRefs = props.buttonRefs,
				buttonWidth = props.buttonWidth,
				padOutsideEdges = props.padOutsideEdges,
				numButtons = props.numButtons,
				buttonPadding = props.buttonPadding,
				updateCanvasPosition = setCanvasPosition,
			},
			ZIndex = 4,
		}),

		IntroScroll = useIntroScroll and React.createElement(IntroScroll, {
			childWidgetIndex = childWidgetIndex,
			scrollingFrameRef = props.scrollingFrameRef,
			updateCanvasPosition = setCanvasPosition,
		}) or nil,
	})
end

return ScrollingListWithArrowsAndGradient