local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Dash = require(parent.Dash)
local React = require(parent.React)

local Divider = require(Foundation.Components.Divider)
local NavigationBarActiveIndicator = require(script.Parent.NavigationBarActiveIndicator)
local NavigationBarTab = require(script.Parent.NavigationBarTab)
local Orientation = require(Foundation.Enums.Orientation)
local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useNavigationBarVariants = require(script.Parent.useNavigationBarVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local v = {
	isDocked = true,
	hasLabels = true,
	orientation = Orientation.Horizontal,
	testId = "--foundation-navigation-bar",
}

local function NavigationBar(p, ref)
	local result = withDefaults(p, v)

	local state, setState = React.useState(result.defaultActiveItemId or Dash.get(result.items, { 1, "id" }))
	local activeItemId = if result.activeItemId ~= nil then result.activeItemId else state

	local onActivated = React.useCallback(function(p)
		setState(p)
		if result.onActivated then
			result.onActivated(p)
		end
	end, { result.onActivated })

	local tokens = useTokens()
	local size_200 = tokens.Size.Size_200
	local orientation = result.orientation
	local navigationBarVariants = useNavigationBarVariants(tokens, orientation, result.isDocked, result.hasLabels)
	local isVertical = orientation == Orientation.Vertical
	local isCapsule = not result.isDocked or isVertical
	local v2 = result.hasLabels and not isVertical
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	local ref4 = React.useRef({})
	local current = React.useMemo(function()
		local current = ref4.current
		for _, item in result.items do
			if not current[item.id] then
				current[item.id] = React.createRef()
			end
		end
		return current
	end, { result.items })

	local isVisible = Dash.some(result.items, function(item)
		return item.id == activeItemId
	end)
	local containerRef = if isCapsule then ref3 else ref or ref2

	local activeIndicator = React.createElement(NavigationBarActiveIndicator, {
		activeItemId = activeItemId,
		isVisible = isVisible,
		isCapsule = isCapsule,
		orientation = orientation,
		containerRef = containerRef,
		tabRefs = current,
		items = result.items,
		hasLabels = v2,
		testId = `{result.testId}--active-indicator`,
	})

	local mapped = Dash.map(result.items, function(item, layoutOrder)
		return React.createElement(NavigationBarTab, {
			key = tostring(item.id),
			item = item,
			isActive = item.id == activeItemId,
			hasLabel = v2,
			isCapsule = isCapsule,
			orientation = orientation,
			onActivated = onActivated,
			LayoutOrder = layoutOrder,
			ref = current[item.id],
			testId = `{result.testId}--item-{item.id}`,
		})
	end)

	if isCapsule then
		local len = #result.items
		local size_150 = tokens.Size.Size_150

		local difference = tokens.Size.Size_2400 - 2 * size_200
		local x = len * difference + math.max(len - 1, 0) * size_150 + tokens.Padding.Medium * 2

		local children = {
			[orientation] = React.createElement(View, {
				tag = navigationBarVariants.capsule.tag,
				sizeConstraint = if not isVertical then { MaxSize = Vector2.new(x, math.huge) } else nil,
				onActivated = Dash.noop,
				stateLayer = { affordance = StateLayerAffordance.None },
				selection = { Selectable = false },
				testId = `{result.testId}--capsule`,
			}, {
				ActiveIndicator = activeIndicator,
				Tabs = React.createElement(View, {
					tag = navigationBarVariants.tabs.tag,
					layout = navigationBarVariants.tabs.layout,
					ref = ref3,
					ZIndex = 2,
					testId = `{result.testId}--tabs`,
				}, mapped),
			}),
		}

		return React.createElement(
			View,
			withCommonProps(result, {
				tag = navigationBarVariants.container.tag,
				ref = ref,
			}),
			children
		)
	end

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = navigationBarVariants.container.tag,
			backgroundStyle = navigationBarVariants.container.backgroundStyle,
			onActivated = Dash.noop,
			stateLayer = { affordance = StateLayerAffordance.None },
			selection = { Selectable = false },
			ref = ref or ref2,
		}),
		{
			ActiveIndicator = activeIndicator,
			Divider = React.createElement(Divider, { testId = `{result.testId}--divider` }),
			Tabs = React.createElement(View, {
				tag = navigationBarVariants.tabs.tag,
				sizeConstraint = navigationBarVariants.tabs.sizeConstraint,
				ZIndex = 2,
				testId = `{result.testId}--tabs`,
			}, mapped),
		}
	)
end

return React.memo(React.forwardRef(NavigationBar))