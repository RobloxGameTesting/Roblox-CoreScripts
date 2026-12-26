local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local Dash = require(parent.Dash)
local React = require(parent.React)

local FillBehavior = require(Foundation.Enums.FillBehavior)
local Flags = require(Foundation.Utility.Flags)
local InputSize = require(Foundation.Enums.InputSize)
local OverflowScrollContainer = require(Foundation.Components.OverflowScrollContainer)
local TabItem = require(script.Parent.TabItem)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local useAnimatedHighlight = require(Foundation.Utility.useAnimatedHighlight)

local v = {
	fillBehavior = FillBehavior.Fill,
	size = InputSize.Medium,
	testId = "--foundation-tabs",
	ZIndex = 1,
}

local function Tabs(p, ref)
	local tokens = useTokens()
	local result = withDefaults(p, v)

	local state, setState = React.useState(result.defaultActiveTabId or Dash.get(result, { 1, "id" }))

	local onActivated = React.useCallback(function(p)
		if result.onActivated then
			result.onActivated(p)
		end
		setState(p)
	end, { result.onActivated })

	local isFill = result.fillBehavior == FillBehavior.Fill
	local activeTabId = result.activeTabId or state
	local result2 = Dash.find(result.tabs, function(tab)
		return tab.id == activeTabId
	end)

	local ref2 = React.useRef(nil)

	local state2, setState2 = React.useBinding(0)
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState2(guiObject.AbsoluteSize.X)
	end, {})

	local ref3 = React.useRef({})
	local current = React.useMemo(function()
		local current = ref3.current
		for _, tab in result.tabs do
			if tab.ref then
				current[tab.id] = tab.ref
			elseif not current[tab.id] then
				current[tab.id] = React.createRef()
			end
		end
		return current
	end, { result.tabs })

	local animatedHighlight = useAnimatedHighlight(
		activeTabId,
		ref or ref2,
		current,
		result.size,
		result.fillBehavior
	)

	local highlightPosition = animatedHighlight.highlightPosition
	local highlightWidth = animatedHighlight.highlightWidth
	local activeItemHeight = animatedHighlight.activeItemHeight

	local size = result.size
	local createElement = React.createElement

	local props = withCommonProps(result, {
		tag = "auto-y no-clip",
		Size = UDim2.fromScale(1, 0),
		sizeConstraint = if not isFill
			then {
				MaxSize = state2:map(function(x: number)
					return Vector2.new(x, math.huge)
				end),
			}
			else nil,
	})

	local reactCreateElement = React.createElement
	local props2 = {
		ref = ref or ref2,
		tag = "col auto-y",
		Size = UDim2.fromScale(1, 0),
	}
	local createElement2 = React.createElement
	local props3 = {
		LayoutOrder = 1,
		tag = "auto-y",
		Size = UDim2.fromScale(1, 0),
		testId = `{result.testId}--wrapper`,
	}
	local createElement3 = React.createElement
	local props4 = {
		LayoutOrder = 1,
		size = result.size,
		scrimBottomInset = tokens.Stroke.Thick,
		testId = `{result.testId}--scroll-container`,
	}
	local createElement4 = React.createElement

	local tag

	if Flags.FoundationFixTabsFitGap then
		tag = "row flex-y-fill auto-xy"
	else
		tag = {
			["row flex-y-fill auto-xy"] = true,
			["gap-large"] = not isFill and (size == InputSize.Small or size == InputSize.XSmall),
		}
	end

	local props5 = {
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		tag = tag,
		Size = if isFill then UDim2.fromScale(1, 0) else nil,
		testId = `{result.testId}--list`,
	}
	local children = {
		TabList = createElement4(
			View,
			props5,
			Dash.map(result.tabs, function(props, layoutOrder)
				return React.createElement(TabItem, {
					id = props.id,
					text = props.text,
					indicator = props.indicator,
					key = tostring(props.id),
					icon = props.icon,
					leading = props.leading,
					trailing = props.trailing,
					isActive = props.id == activeTabId,
					onActivated = onActivated,
					LayoutOrder = layoutOrder,
					fillBehavior = result.fillBehavior,
					size = result.size,
					isDisabled = props.isDisabled,
					testId = `{result.testId}--item-{props.id}`,
					ref = current[props.id],
				})
			end)
		),
	}
	local children2 = {
		ScrollContainer = createElement3(
			OverflowScrollContainer,
			props4,
			children
		),

		Border = React.createElement(View, {
			LayoutOrder = 2,
			AnchorPoint = Vector2.new(0, 1),
			Size = UDim2.new(1, 0, 0, tokens.Stroke.Thick),
			Position = UDim2.fromScale(0, 1),
			backgroundStyle = tokens.Color.Stroke.Default,
			testId = `{result.testId}--border`,
		}),
	}
	local children3 = {
		Wrapper = createElement2(View, props3, children2),

		Content = if result2 and result2.content
			then React.createElement(View, {
				LayoutOrder = 2,
				tag = "auto-y",
				Size = UDim2.fromScale(1, 0),
				testId = `{result.testId}--content`,
			}, result2.content)
			else nil,
	}
	local children4 = {
		Tabs = reactCreateElement(View, props2, children3),

		AnimatedBorder = React.createElement(View, {
			LayoutOrder = 0,
			ZIndex = result.ZIndex + 1,
			Size = highlightWidth:map(function(xOffset)
				return UDim2.fromOffset(xOffset, tokens.Stroke.Thick)
			end),
			AnchorPoint = Vector2.new(0, 1),
			Position = React.joinBindings({ highlightPosition, activeItemHeight }):map(function(offsets): UDim2
				local offset, offset2 = offsets[1], offsets[2]
				return UDim2.fromOffset(offset, offset2)
			end),
			backgroundStyle = tokens.Color.System.Contrast,
			testId = `{result.testId}--animated-border`,
		}),
	}
	return createElement(View, props, children4)
end

return React.memo(React.forwardRef(Tabs))