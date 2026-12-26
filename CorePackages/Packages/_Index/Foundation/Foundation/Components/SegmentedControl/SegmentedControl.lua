local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Dash = require(parent.Dash)
local React = require(parent.React)

local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)

local ControlState = require(Foundation.Enums.ControlState)

local FillBehavior = require(Foundation.Enums.FillBehavior)

local InputSize = require(Foundation.Enums.InputSize)

local SegmentedControlVariant = require(Foundation.Enums.SegmentedControlVariant)

local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)

local useAnimatedHighlight = require(Foundation.Utility.useAnimatedHighlight)
local withDefaults = require(Foundation.Utility.withDefaults)

local Segment = require(script.Parent.Segment)
local useSegmentedControlVariants = require(script.Parent.useSegmentedControlVariants)

local Flags = require(Foundation.Utility.Flags)

local v = {
	size = InputSize.Medium,
	variant = SegmentedControlVariant.Filled,
	fillBehavior = FillBehavior.Fit,
	testId = "--foundation-segmented-control",
	ZIndex = 1,
}

local function SegmentedControl(p, ref)
	local result = withDefaults(p, v)
	local variant = if Flags.FoundationSegmentedControlBeta then result.variant else nil

	local fillBehavior = if Flags.FoundationSegmentedControlBeta then result.fillBehavior else nil

	local tokens = useTokens()
	local segmentedControlVariants = useSegmentedControlVariants(
		tokens,
		result.size,
		if Flags.FoundationSegmentedControlBeta then variant else nil,
		if Flags.FoundationSegmentedControlBeta then fillBehavior else nil,
		result.isCircular
	)
	local isFill = if Flags.FoundationSegmentedControlBeta then fillBehavior == FillBehavior.Fill else nil

	local ref2 = React.useRef(nil)

	local ref3 = React.useRef({})
	local current = React.useMemo(function()
		local current = ref3.current
		for _, segment in result.segments do
			if segment.ref then
				current[segment.id] = segment.ref
			elseif not current[segment.id] then
				current[segment.id] = React.createRef()
			end
		end
		return current
	end, { result.segments })

	local animatedHighlight = useAnimatedHighlight(
		result.value,
		ref or ref2,
		current,
		if Flags.FoundationSegmentedControlBeta then result.size else nil,
		if Flags.FoundationSegmentedControlBeta then fillBehavior else nil
	)

	local activeItemHeight = animatedHighlight.activeItemHeight
	local highlightPosition = animatedHighlight.highlightPosition
	local highlightWidth = animatedHighlight.highlightWidth
	local state, setState = React.useBinding(Vector2.new(0, 0))

	local callback = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize)
	end, { segmentedControlVariants.container.tag })

	local onAbsoluteSizeChanged = React.useCallback(function(p)
		if result.onAbsoluteSizeChanged then
			result.onAbsoluteSizeChanged(p)
		end
		callback(p)
	end, { result.onAbsoluteSizeChanged, callback })

	local callback2 = React.useCallback(function(p)
		local dy = 0
		if p.current then
			local current2 = current[result.value].current
			if current2 then
				dy = current2.AbsolutePosition.Y - p.current.AbsolutePosition.Y
			end
		end
		return dy
	end, { result.value })

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = Flags.FoundationSegmentedControlBeta and isFill and "size-full-0 auto-y" or nil,
			Size = if Flags.FoundationSegmentedControlBeta
				then (if not isFill then state:map(function(vector: Vector2)
					return UDim2.fromOffset(vector.X, vector.Y)
				end) else nil)
				else state:map(function(vector: Vector2)
					return UDim2.fromOffset(vector.X, vector.Y)
				end),
		}),
		{
			SegmentsContainer = React.createElement(
				View,
				withDefaults({
					tag = segmentedControlVariants.container.tag,
					stroke =
						if Flags.FoundationSegmentedControlBeta then segmentedControlVariants.container.stroke else nil,
					ref = ref or ref2,
					testId = `{result.testId}--segments-container`,
				}, { onAbsoluteSizeChanged = onAbsoluteSizeChanged }),
				Dash.map(result.segments, function(props, index: number)
					local layoutOrder = (index - 1) * 2 + 1
					return React.createElement(React.Fragment, { key = tostring(props.id) }, {
						Segment = React.createElement(Segment, {
							id = props.id,
							size = result.size,
							variant = if Flags.FoundationSegmentedControlBeta then variant else nil,
							fillBehavior = if Flags.FoundationSegmentedControlBeta then fillBehavior else nil,
							isCircular = result.isCircular,
							text = props.text,
							icon = props.icon,
							isActive = props.id == result.value,
							onActivated = result.onActivated,
							LayoutOrder = layoutOrder,
							testId = `{result.testId}--segment-{props.id}`,
							ref = current[props.id],
						}),
					})
				end)
			),
			Overlay = React.createElement(View, {
				tag = segmentedControlVariants.segment.tag,
				backgroundStyle = if Flags.FoundationSegmentedControlBeta
					then tokens.Color.Shift.Shift_300
					else tokens.Color.Shift.Shift_400,
				Size = React.joinBindings({ highlightWidth, activeItemHeight }):map(function(list)
					return UDim2.fromOffset(list[1], list[2])
				end),
				Position = highlightPosition:map(function(xOffset: number): UDim2
					local yOffset = callback2(ref or ref2)
					return UDim2.fromOffset(xOffset, yOffset)
				end),
				ZIndex = result.ZIndex + 1,
				testId = `{result.testId}--animated-overlay`,
			}),
		}
	)
end

return React.memo(React.forwardRef(SegmentedControl))