local parent = script:FindFirstAncestor("Components").Parent
local parent2 = parent.Parent
local InlineLayoutElements = script:FindFirstAncestor("InlineLayoutElements")

local React = require(parent2.React)
local Foundation = require(parent2.Foundation)

local useTokens = Foundation.Hooks.useTokens
local InlineSpanElement = require(InlineLayoutElements.InlineSpanElement)
local HoverContext = require(InlineLayoutElements.HoverContext)
local RenderableInlineElement = require(InlineLayoutElements.RenderableInlineElement)

local LinkElement = {}

function HoverContextWrapper(props)
	local hoverContext, fn = HoverContext.useHoverContext(props.id)
	local onStateChanged = React.useCallback(function(p)
		fn(p == Foundation.Enums.ControlState.Hover)
	end, { fn })
	local tokens = useTokens()
	local hover = tokens.Color.State.Hover

	return React.createElement(Foundation.View, {
		tag = "size-0-0 auto-xy row",
		LayoutOrder = props.LayoutOrder,
		onActivated = props.onActivated,
		backgroundStyle = if hoverContext then hover else nil,
		onStateChanged = onStateChanged,
		stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
	}, props.children)
end

function LinkElement.new(a, b)
	return InlineSpanElement.new(HoverContextWrapper, b, a)
end

return LinkElement