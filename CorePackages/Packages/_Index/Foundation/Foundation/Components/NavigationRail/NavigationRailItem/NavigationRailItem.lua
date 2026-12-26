local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local ControlState = require(Foundation.Enums.ControlState)
local IconSize = require(Foundation.Enums.IconSize)
local MorphingRow = require(script.Parent.MorphingRow)
local MorphingRowIndicator = require(script.Parent.MorphingRowIndicator)
local NavigationRailItemContext = require(script.Parent.NavigationRailItemContext)
local NavigationRailItemIcon = require(script.Parent.NavigationRailItemIcon)
local NavigationRailTooltip = require(script.Parent.NavigationRailTooltip)
local SectionHeader = require(script.Parent.SectionHeader)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local getIndicatorRing = require(script.Parent.getIndicatorRing)
local useSettledRailCollapse = require(script.Parent.Parent.useSettledRailCollapse)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local options = {
	collapsedLabels = false,
	hasDivider = false,
	isActive = false,
	isCollapsed = false,
	testId = "--foundation-navigation-rail-item",
}

local function NavigationRailTab(p, p2)
	local result = withDefaults(p, options)
	local tokens = useTokens()
	local navigationRailItem = React.useContext(NavigationRailItemContext)
	local state, onStateChanged = React.useState(ControlState.Default)
	local ref = React.useRef(nil)
	React.useImperativeHandle(p2, function()
		return ref.current
	end, {})

	local isHeld = navigationRailItem.heldWidth ~= nil and not result.isCollapsed
	local settledRailCollapse = useSettledRailCollapse(result.isCollapsed)
	local railWidth = navigationRailItem.railWidth or settledRailCollapse.railWidth
	local collapseProgress = navigationRailItem.collapseProgress or settledRailCollapse.collapseProgress

	local hasOnActivated = result.onActivated ~= nil or result.onRailActivated ~= nil
	local callback = React.useCallback(function()
		local onActivated = result.onActivated
		if onActivated ~= nil then
			onActivated()
			return
		end
		local onRailActivated = result.onRailActivated
		local id = result.id
		if onRailActivated ~= nil and id ~= nil then
			onRailActivated(id)
		end
	end, { result.onActivated, result.onRailActivated, result.id })

	local value = result.indicator and result.indicator.value
	local icon = React.createElement(NavigationRailItemIcon, {
		icon = if result.isActive and result.selectedIcon then result.selectedIcon else result.icon,
		isActive = result.isActive,
		size = IconSize.Medium,
		style = if result.isActive then tokens.Color.Content.Emphasis else tokens.Color.Content.Default,
		testId = `{result.testId}--icon`,
	})
	local indicatorRing, indicatorPlate = getIndicatorRing(
		tokens,
		navigationRailItem.backgroundStyle or tokens.Color.Common.NavigationBar,
		value,
		result.collapsedLabels,
		result.isActive,
		if hasOnActivated then state else ControlState.Default
	)
	return React.createElement(
		View,
		withCommonProps(result, { tag = "col size-full-0 auto-y" }),
		{
			SectionHeader = React.createElement(SectionHeader, {
				hasDivider = result.hasDivider,
				sectionTitle = result.sectionTitle,
				isCompact = result.isCollapsed,
				isTargetCollapsed = navigationRailItem.isTargetCollapsed,
				testId = result.testId,
				isHeld = isHeld,
				heldWidth = navigationRailItem.heldWidth,
				isResizing = navigationRailItem.isResizing,
				collapseProgress = collapseProgress,
				LayoutOrder = 1,
				railWidth = railWidth,
			}),
			Row = React.createElement(MorphingRow, {
				LayoutOrder = 2,
				railWidth = railWidth,
				collapseProgress = collapseProgress,
				showCaption = result.collapsedLabels,
				showSideLabel = result.collapsedLabels or not result.isCollapsed,
				rowRef = ref,
				text = result.text,
				icon = icon,
				indicator = result.indicator,
				indicatorMask = indicatorRing,
				indicatorPlate = indicatorPlate,
				onStateChanged = onStateChanged,
				isActive = result.isActive,
				isResizing = navigationRailItem.isResizing,
				onActivated = if hasOnActivated then callback else nil,
				testId = result.testId,
			}),

			Tooltip = React.createElement(NavigationRailTooltip, {
				title = result.tooltipText or result.text,
				anchorRef = ref,
				noLabel = result.isCollapsed and not result.collapsedLabels,
				isHovered = state == ControlState.Hover,
				testId = `{result.testId}--tooltip`,
			}),
		}
	)
end

return React.memo(React.forwardRef(NavigationRailTab))