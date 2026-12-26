local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local NavigationBarTab = require(script.Parent.NavigationBarTab)
local Orientation = require(Foundation.Enums.Orientation)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useAnimatedHighlightByOrientation = require(Foundation.Utility.useAnimatedHighlightByOrientation)
local useNavigationBarVariants = require(script.Parent.useNavigationBarVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function NavigationBarActiveIndicator(props)
	local tokens = useTokens()
	local isVertical = props.orientation == Orientation.Vertical
	local navigationBarVariants = useNavigationBarVariants(
		tokens,
		props.orientation,
		not props.isCapsule,
		props.hasLabels
	)
	local indicator = navigationBarVariants.indicator
	local list = { props.items, props.hasLabels }
	local animatedHighlightByOrientation = useAnimatedHighlightByOrientation(
		props.orientation,
		props.activeItemId,
		props.containerRef,
		props.tabRefs,
		list
	)

	local function toOffset(a: number, b: number): UDim2 -- 2 equivalent calls inferred from this helper
		return if isVertical then UDim2.fromOffset(b, a) else UDim2.fromOffset(a, b)
	end

	return React.createElement(View, {
		tag = indicator.tag,
		backgroundStyle = indicator.backgroundStyle,
		Size = React.joinBindings({ animatedHighlightByOrientation.size, animatedHighlightByOrientation.crossSize }):map(function(list)
			return toOffset(list[1] + 2 * indicator.overhang, indicator.thickness or list[2] - 2 * indicator.inset) -- inferred equivalent call
		end),
		Position = animatedHighlightByOrientation.position:map(function(value: number)
			return toOffset(value - indicator.overhang, indicator.inset) -- inferred equivalent call
		end),
		Visible = props.isVisible,
		ZIndex = indicator.ZIndex,
		testId = props.testId,
	})
end

return NavigationBarActiveIndicator