local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local NavigationRailItemContext = require(script.Parent.NavigationRailItem.NavigationRailItemContext)
local SectionHeader = require(script.Parent.NavigationRailItem.SectionHeader)
local View = require(Foundation.Components.View)

local function NavigationRailBreak(props)
	local navigationRailItem = React.useContext(NavigationRailItemContext)
	local isHeld = navigationRailItem.heldWidth ~= nil and not props.isCollapsed

	if props.sectionTitle == nil and props.hasDivider ~= true then
		return nil
	end

	return React.createElement(View, {
		tag = "col size-full-0 auto-y",
		LayoutOrder = props.LayoutOrder,
		testId = props.testId,
	}, {
		Header = React.createElement(SectionHeader, {
			hasDivider = props.hasDivider == true,
			sectionTitle = props.sectionTitle,
			isCompact = props.isCollapsed,
			isTargetCollapsed = navigationRailItem.isTargetCollapsed,
			testId = props.testId,
			isHeld = isHeld,
			heldWidth = navigationRailItem.heldWidth,
			isListBreak = true,
			isResizing = navigationRailItem.isResizing,
			collapseProgress = navigationRailItem.collapseProgress,
			LayoutOrder = 1,
			railWidth = navigationRailItem.railWidth,
		}),
	})
end

return NavigationRailBreak