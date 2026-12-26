local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Otter = require(parent.Otter)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local ControlState = require(Foundation.Enums.ControlState)
local Flags = require(Foundation.Utility.Flags)
local InputSize = require(Foundation.Enums.InputSize)
local Scrim = require(script.Parent.Scrim)
local ScrollView = require(Foundation.Components.ScrollView)
local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local Visibility = require(Foundation.Enums.Visibility)
local useClippingRect = require(script.Parent.useClippingRect)
local usePreferredInput = require(Foundation.Utility.usePreferredInput)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local v = {
	size = InputSize.Medium,
	scrimBottomInset = 0,
	testId = "--foundation-overflow-scroll-container",
}

local function OverflowScrollContainer(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(false)
	local state3, setState3 = React.useState(false)
	local state4, setState4 = React.useState(false)
	local state5, setState5 = React.useState(false)
	local forceHovered = result.forceHovered or state3 or state4 or state5
	local preferredInput = usePreferredInput()
	local forcePreferredInput = result.forcePreferredInput or preferredInput
	local ref2 = React.useRef(nil)
	local clippingRect, v2 = useClippingRect(ref2)

	local rowHeight, setRowHeight = React.useBinding(0)

	local motor = ReactOtter.useMotor(0, function(x)
		local current = ref2.current
		if not current then
			return
		end
		current.CanvasPosition = Vector2.new(x, 0)
	end)

	local callback = React.useCallback(function(scrollingFrame)
		setRowHeight(scrollingFrame.AbsoluteWindowSize.Y)

		if scrollingFrame.AbsoluteWindowSize.X == 0 then
			return
		end

		setState2(scrollingFrame.CanvasPosition.X > 0)
		setState(
			scrollingFrame.AbsoluteWindowSize.X + scrollingFrame.CanvasPosition.X < scrollingFrame.AbsoluteCanvasSize.X - 1
		)
	end, {})

	local callback2 = React.useCallback(function(x: number)
		local current = ref2.current
		if not current then
			return
		end

		local dx = math.max(current.AbsoluteCanvasSize.X - current.AbsoluteWindowSize.X, 0)
		local v = current.AbsoluteWindowSize.X * 0.8
		local v3 = current.AbsoluteWindowSize.X * 0.19999999999999996
		local lastDx = current.CanvasPosition.X + x * v

		if x > 0 and v3 >= dx - lastDx then
			lastDx = dx
		elseif x < 0 and lastDx <= v3 then
			lastDx = 0
		end

		lastDx = math.clamp(lastDx, 0, dx)
		motor(Otter.ease(lastDx, {
			duration = tokens.Time.Time_200,
			easingStyle = Enum.EasingStyle.Quad,
			startingValue = current.CanvasPosition.X,
		}))
	end, { tokens })

	local onActivated = React.useCallback(function()
		callback2(-1)
	end, { callback2 })

	local onActivated2 = React.useCallback(function()
		callback2(1)
	end, { callback2 })

	local onStateChanged = React.useCallback(function(p)
		setState3(p == ControlState.Hover or p == ControlState.Pressed)
	end, {})

	local onStateChanged2 = React.useCallback(function(p)
		setState4(p == ControlState.Hover or p == ControlState.Pressed)
	end, {})

	local onStateChanged3 = React.useCallback(function(p)
		setState5(p == ControlState.Hover or p == ControlState.Pressed)
	end, {})

	React.useEffect(function()
		if ref2.current then
			callback(ref2.current)
		end
	end, {})

	return React.createElement(
		View,
		withCommonProps(result, {
			ref = ref,
			tag = "size-full-0 auto-y",
		}),
		{
			Scroll = React.createElement(ScrollView, {
				tag = "size-full-0 auto-y",
				ClipsDescendants = not v2,
				onStateChanged = onStateChanged,
				stateLayer = { affordance = StateLayerAffordance.None },
				onCanvasPositionChanged = callback,
				onAbsoluteCanvasSizeChanged = callback,
				onAbsoluteWindowSizeChanged = callback,
				scrollingFrameRef = ref2,
				selection = { Selectable = false },
				layout = { FillDirection = Enum.FillDirection.Horizontal },
				scroll = {
					AutomaticSize = Enum.AutomaticSize.Y,
					AutomaticCanvasSize = Enum.AutomaticSize.X,
					CanvasSize = UDim2.fromScale(0, 1),
					ScrollingDirection = Enum.ScrollingDirection.X,
					scrollBarVisibility = Visibility.None,
				},
				testId = `{result.testId}--scroll`,
			}, result.children),

			ScrimLayer = React.createElement(View, {
				tag = "row flex-between",

				Position = clippingRect:map(function(rect: Rect)
					return UDim2.fromOffset(
						if Flags.FoundationScrimLayerPixelSnap then math.floor(rect.Min.X) else rect.Min.X,
						0
					)
				end),

				Size = clippingRect:map(function(rect: Rect)
					return UDim2.new(
						0,
						if Flags.FoundationScrimLayerPixelSnap then math.ceil(rect.Max.X) - math.floor(rect.Min.X) else rect.Max.X - rect.Min.X,
						1,
						-result.scrimBottomInset
					)
				end),
				ZIndex = 2,
				testId = `{result.testId}--scrim-layer`,
			}, {
				ScrimStart = React.createElement(Scrim, {
					LayoutOrder = 1,
					size = result.size,
					rowHeight = rowHeight,
					alignment = Enum.HorizontalAlignment.Left,
					isHovered = forceHovered,
					preferredInput = forcePreferredInput,
					isVisible = result.forceScrimsVisible or state2,
					onActivated = onActivated,
					onStateChanged = onStateChanged2,
					testId = `{result.testId}--scrim-start`,
				}),

				ScrimEnd = React.createElement(Scrim, {
					LayoutOrder = 2,
					size = result.size,
					rowHeight = rowHeight,
					alignment = Enum.HorizontalAlignment.Right,
					isHovered = forceHovered,
					preferredInput = forcePreferredInput,
					isVisible = result.forceScrimsVisible or state,
					onActivated = onActivated2,
					onStateChanged = onStateChanged3,
					testId = `{result.testId}--scrim-end`,
				}),
			}),
		}
	)
end

return React.memo(React.forwardRef(OverflowScrollContainer))