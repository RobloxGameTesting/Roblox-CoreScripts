local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local ScrollView = require(Foundation.Components.ScrollView)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local withCommonProps = require(Foundation.Utility.withCommonProps)

local function computeAutomaticSize(p)
	if p.autoSize then
		return if p.isOverMaxHeight then Enum.AutomaticSize.X else Enum.AutomaticSize.XY
	end
	return if p.isOverMaxHeight then Enum.AutomaticSize.None else Enum.AutomaticSize.Y
end

local function computeSize(data): UDim2
	local udim = if data.isOverMaxHeight and data.maxHeight then UDim.new(0, data.maxHeight) else UDim.new()
	return if data.autoSize then UDim2.new(UDim.new(), udim) else UDim2.new(data.width or UDim.new(), udim)
end

local function BaseMenuScrollContainer(props)
	local binding = React.useBinding(true)
	local binding2 = React.useBinding(nil)
	local autoSize = props.autoSize or binding
	local width = props.width or binding2
	local maxHeight = props.maxHeight

	local canvasSize, setCanvasSize = React.useBinding(UDim2.fromScale(0, 1))

	local isOverMaxHeight = React.useMemo(function()
		return React.joinBindings({ canvasSize = canvasSize, maxHeight = maxHeight }):map(function(value)
			return value.maxHeight ~= nil and value.canvasSize.Y.Offset > value.maxHeight
		end)
	end, { maxHeight })

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		return setCanvasSize(UDim2.fromOffset(guiObject.AbsoluteSize.X, guiObject.AbsoluteSize.Y))
	end, { setCanvasSize })

	local automaticSize = React.joinBindings({ autoSize = autoSize, isOverMaxHeight = isOverMaxHeight }):map(computeAutomaticSize)

	return React.createElement(
		ScrollView,
		withCommonProps(props.scrollViewProps, {
			ref = props.scrollViewProps.ref,
			sizeConstraint = props.scrollViewProps.sizeConstraint,
			tag = props.scrollViewProps.tag,
			scrollingFrameRef = props.scrollViewProps.scrollingFrameRef,
			scroll = {
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				AutomaticSize = automaticSize,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				CanvasSize = canvasSize,
			},
			AutomaticSize = automaticSize,
			Size = React.joinBindings({
				autoSize = autoSize,
				width = width,
				isOverMaxHeight = isOverMaxHeight,
				maxHeight = maxHeight,
			}):map(computeSize),
		}),
		React.createElement(View, {
			tag = "col size-full-0 auto-y",
			onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		}, props.children)
	)
end

return BaseMenuScrollContainer