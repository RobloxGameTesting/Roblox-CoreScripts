local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local NavigationRailItemContext = require(script.Parent.NavigationRailItem.NavigationRailItemContext)
local getLabelTransparency = require(script.Parent.getLabelTransparency)
local useSettledRailCollapse = require(script.Parent.useSettledRailCollapse)

local function useNavigationRailCollapse()
	local navigationRailItem = React.useContext(NavigationRailItemContext)
	local settledRailCollapse = useSettledRailCollapse(false)
	local collapseProgress = navigationRailItem.collapseProgress or settledRailCollapse.collapseProgress
	local labelTransparency = React.useMemo(function()
		return collapseProgress:map(getLabelTransparency)
	end, { collapseProgress })

	return {
		isAnimating = navigationRailItem.isResizing == true,
		isCollapsed = navigationRailItem.isTargetCollapsed == true,
		labelTransparency = labelTransparency,
		progress = collapseProgress,
	}
end

return useNavigationRailCollapse