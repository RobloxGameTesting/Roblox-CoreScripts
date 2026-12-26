local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Types = require(Foundation.Components.Types)

local withCommonProps = require(Foundation.Utility.withCommonProps)

local Knob = require(Foundation.Components.Knob)
local View = require(Foundation.Components.View)

local ColorNamespace = require(Foundation.Enums.ColorNamespace)
local PresentationContext = require(Foundation.Providers.Style.PresentationContext)

local InputSize = require(Foundation.Enums.InputSize)

local calculateSliderFraction = require(script.Parent.calculateSliderFraction)
local getGuiInputPosition = require(script.Parent.getGuiInputPosition)

local value = { colorNamespace = ColorNamespace.Inverse }

local function SliderThumb(props)
	local ref = React.useRef(props.fraction:getValue())

	local callback = React.useCallback(function()
		ref.current = props.fraction:getValue()
		if props.onDragStarted then
			props.onDragStarted()
		end
	end, { props.fraction, props.onDragStarted })

	local callback2 = React.useCallback(function(_, vector2: Vector2)
		local current = props.trackRef.current
		if not current then
			return
		end
		local sliderFraction = calculateSliderFraction(getGuiInputPosition(vector2, current), current, props.isVertical)
		local bounds, max = props.getBounds()
		local current2 = math.clamp(sliderFraction, bounds, max)
		if current2 ~= ref.current then
			ref.current = current2
			props.onSeek(current2)
		end
	end, { props.trackRef, props.isVertical, props.getBounds, props.onSeek })

	local callback3 = React.useCallback(function()
		if props.onDragEnded then
			props.onDragEnded()
		end
	end, { props.onDragEnded })

	local mapped = props.fraction:map(function(xScale: number)
		return if props.isVertical then UDim2.fromScale(0.5, 1 - xScale) else UDim2.fromScale(xScale, 0.5)
	end)
	local v = if props.isContained
		then props.fraction:map(function(x: number)
			return if props.isVertical then Vector2.new(0.5, 1 - x) else Vector2.new(x, 0.5)
		end)
		else Vector2.new(0.5, 0.5)

	local knob
	if props.knobAppearance then
		knob = React.createElement(Knob, {
			size = props.knobAppearance.size,
			style = props.knobAppearance.style,
			stroke = props.knobAppearance.stroke,
			hasShadow = props.knobAppearance.hasShadow,
			testId = `{props.testId}--knob`,
		})
	end

	local v2 = {
		AnchorPoint = props.AnchorPoint or v,
		Position = props.Position or mapped,
		ZIndex = props.ZIndex or 2,
		Visible = props.Visible,
		LayoutOrder = props.LayoutOrder,
		onAbsoluteSizeChanged = props.onAbsoluteSizeChanged,
		onAbsolutePositionChanged = props.onAbsolutePositionChanged,
		testId = props.testId,
	}

	return React.createElement(
		View,
		withCommonProps(v2, { tag = "size-0-0 auto-xy" }),
		{
			DragTarget = React.createElement(View, {
				tag = "size-full",
				ZIndex = 2,
				testId = `{props.testId}--drag-target`,
			}, {
				DragDetector = if props.isDragEnabled ~= false
					then React.createElement("UIDragDetector", {
						DragStyle = Enum.UIDragDetectorDragStyle.Scriptable,
						[React.Event.DragStart] = callback,
						[React.Event.DragContinue] = callback2,
						[React.Event.DragEnd] = callback3,
						Enabled = not props.isDisabled,
					})
					else nil,
			}),
			Knob = if props.knob
				then React.createElement(View, {
					tag = "size-0-0 auto-xy",
					testId = `{props.testId}--custom-knob`,
				}, props.knob)
				else React.createElement(
					PresentationContext.Provider,
					{ value = value },
					{ Knob = knob }
				),
		}
	)
end

return SliderThumb