local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Divider = require(Foundation.Components.Divider)
local NavigationRailBreak = require(script.Parent.NavigationRailBreak)
local NavigationRailItemContext = require(script.Parent.NavigationRailItem.NavigationRailItemContext)
local NavigationRailItem = require(script.Parent.NavigationRailItem)
local Orientation = require(Foundation.Enums.Orientation)
local Pane = require(script.Parent.Pane.Pane)
local PaneTypes = require(script.Parent.Pane.PaneTypes)
local ScrollView = require(Foundation.Components.ScrollView)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local Visibility = require(Foundation.Enums.Visibility)
local useEasedProgress = require(script.Parent.Pane.useEasedProgress)
local useNavigationRailVariants = require(script.Parent.useNavigationRailVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local options = {
	collapsedLabels = false,
	isCollapsed = false,
	stickyFooter = false,
	stickyHeader = false,
	testId = "--foundation-navigation-rail",
}

local function renderItems(props)
	local children = {}

	for layoutOrder, item in props.items do
		if item.text == nil then
			children[tostring(item.id)] = React.createElement(NavigationRailBreak, {
				hasDivider = item.hasDivider,
				sectionTitle = item.sectionTitle,
				isCollapsed = props.isCollapsed,
				LayoutOrder = layoutOrder,
				testId = item.testId or `{props.testId}--break-{item.id}`,
			})
		else
			children[tostring(item.id)] = React.createElement(NavigationRailItem, {
				text = item.text,
				icon = item.icon,
				selectedIcon = item.selectedIcon,
				indicator = item.indicator,
				hasDivider = item.hasDivider,
				sectionTitle = item.sectionTitle,
				isActive = item.id == props.activeItemId,
				isCollapsed = props.isCollapsed,
				collapsedLabels = props.collapsedLabels,
				id = item.id,
				onActivated = item.onActivated,
				onRailActivated = props.onActivated,
				LayoutOrder = layoutOrder,
				testId = item.testId or `{props.testId}--item-{item.id}`,
			})
		end
	end

	return children
end

local function NavigationRail(p, ref)
	local result = withDefaults(p, options)
	local tokens = useTokens()
	local navigationRailVariants = useNavigationRailVariants(tokens, result.isCollapsed)

	local navigationBar = tokens.Color.Common.NavigationBar
	local width = navigationRailVariants.container.width
	local widths = navigationRailVariants.widths

	local easedProgress, isResizing = useEasedProgress(width)

	local isCollapsed = result.isCollapsed and not isResizing

	local collapseProgress = React.useMemo(function()
		return easedProgress:map(function(value: number)
			return 1 - math.clamp((value - widths.collapsed) / (widths.expanded - widths.collapsed), 0, 1)
		end)
	end, { easedProgress, widths })

	local size = React.useMemo(function()
		return easedProgress:map(function(xOffset: number)
			return UDim2.new(0, xOffset, 1, 0)
		end)
	end, { easedProgress })

	local pane = result.pane
	local easedProgress2, isAnimating = useEasedProgress(if pane ~= nil and pane.isOpen then 1 else 0)
	local expanded = navigationRailVariants.widths.expanded

	local result2 = React.useMemo(function()
		return React.joinBindings({ rail = easedProgress, pane = easedProgress2 }):map(function(value)
			return UDim2.new(0, value.rail + expanded * value.pane, 1, 0)
		end)
	end, { easedProgress, easedProgress2, expanded })

	local position = React.useMemo(function()
		return easedProgress:map(function(xOffset: number)
			return UDim2.fromOffset(xOffset, 0)
		end)
	end, { easedProgress })

	local value = React.useMemo(
		function()
			return {
				backgroundStyle = navigationBar,
				collapseProgress = collapseProgress,
				heldWidth =
					if isResizing and not result.collapsedLabels then navigationRailVariants.items.heldWidth else nil,
				isResizing = isResizing,
				isTargetCollapsed = result.isCollapsed,
				railWidth = easedProgress,
			}
		end,
		{
			navigationBar,
			collapseProgress,
			isResizing,
			result.collapsedLabels,
			navigationRailVariants.items.heldWidth,
			result.isCollapsed,
			easedProgress,
		}
	)

	local state, setState = React.useBinding(0)

	local onAbsoluteWindowSizeChanged = React.useCallback(function(p)
		setState(p.AbsoluteWindowSize.Y)
	end, {})

	local size2 = React.useMemo(function()
		return state:map(function(yOffset: number)
			return UDim2.new(1, 0, 0, yOffset)
		end)
	end, { state })

	local tag
	if result.collapsedLabels then
		tag = navigationRailVariants.labeledList.tag
	else
		tag = navigationRailVariants.items.tag
	end

	local footerItems = result.footerItems
	local footerItems2
	if footerItems ~= nil and #footerItems > 0 then
		footerItems2 = React.createElement(
			View,
			{
				tag = if result.collapsedLabels
					then navigationRailVariants.labeledFooterItems.tag
					else navigationRailVariants.footerItems.tag,
				LayoutOrder = 2,
				testId = `{result.testId}--footer-items`,
			},
			renderItems({
				items = footerItems,
				activeItemId = result.activeItemId,
				isCollapsed = isCollapsed,
				collapsedLabels = result.collapsedLabels,
				onActivated = result.onActivated,
				testId = result.testId,
			})
		)
	end

	local element
	if result.header ~= nil then
		element = React.createElement(View, {
			tag = navigationRailVariants.header.tag,
			LayoutOrder = 1,
			testId = `{result.testId}--header`,
		}, result.header)
	end

	local items = React.createElement(
		View,
		{
			tag = tag,
			LayoutOrder = 2,
			testId = `{result.testId}--items`,
		},
		renderItems({
			items = result.items,
			activeItemId = result.activeItemId,
			isCollapsed = isCollapsed,
			collapsedLabels = result.collapsedLabels,
			onActivated = result.onActivated,
			testId = result.testId,
		})
	)

	local element2
	if result.footer ~= nil or footerItems2 ~= nil then
		element2 = React.createElement(View, {
			tag = navigationRailVariants.block.tag,
			LayoutOrder = 3,
			testId = `{result.testId}--footer-block`,
		}, {
			Footer = if result.footer ~= nil
				then React.createElement(View, {
					tag = navigationRailVariants.footerItems.tag,
					LayoutOrder = 1,
					testId = `{result.testId}--footer`,
				}, result.footer)
				else nil,

			FooterItems = footerItems2,
		})
	end

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = navigationRailVariants.container.tag,
			backgroundStyle = navigationBar,
			Size = if pane ~= nil then result2 else size,
			selectionGroup = true,
			ref = ref,
		}),
		{
			Content = React.createElement(NavigationRailItemContext.Provider, { value = value }, {
				Content = React.createElement(View, {
					tag = navigationRailVariants.content.tag,
					Size = size,
				}, {
					Header = if result.stickyHeader then element else nil,

					Body = React.createElement(ScrollView, {
						tag = navigationRailVariants.body.tag,
						LayoutOrder = 2,
						selection = { Selectable = false },
						scroll = {
							AutomaticCanvasSize = Enum.AutomaticSize.Y,
							CanvasSize = UDim2.fromScale(1, 0),
							ScrollingDirection = Enum.ScrollingDirection.Y,
							scrollBarVisibility = if result.isCollapsed then Visibility.None else nil,
						},
						onAbsoluteWindowSizeChanged = onAbsoluteWindowSizeChanged,
						testId = `{result.testId}--body`,
					}, {
						Column = React.createElement(View, {
							tag = navigationRailVariants.column.tag,
							Size = size2,
							testId = `{result.testId}--column`,
						}, {
							Top = React.createElement(View, {
								tag = navigationRailVariants.block.tag,
								LayoutOrder = 1,
							}, {
								Header = if not result.stickyHeader then element else nil,
								Items = items,
							}),
							Bottom = if not result.stickyFooter then element2 else nil,
						}),
					}),

					Footer = if result.stickyFooter then element2 else nil,
				}),
			}),

			Pane = if pane ~= nil
				then React.createElement(Pane, {
					isAnimating = isAnimating,
					openProgress = easedProgress2,
					Position = position,
					railTestId = result.testId,
					pane = pane,
					testId = `{result.testId}--pane`,
					width = expanded,
				})
				else nil,

			Edge = React.createElement(Divider, {
				orientation = Orientation.Vertical,
				AnchorPoint = navigationRailVariants.edge.AnchorPoint,
				Position = navigationRailVariants.edge.Position,
				testId = `{result.testId}--edge`,
			}),
		}
	)
end

return React.memo(React.forwardRef(NavigationRail))