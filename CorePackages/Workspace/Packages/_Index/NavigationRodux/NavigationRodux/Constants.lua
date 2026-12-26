local NavigationRodux = script:FindFirstAncestor("NavigationRodux")
local parent = NavigationRodux.Parent

local SharedFlags = require(parent.SharedFlags)
local FFlagAppIaHomeSubTab = SharedFlags.FFlagAppIaHomeSubTab

return {
	TempRnSwitchNavigatorName = "RootSwitchNavigator",
	HomeContainerName = FFlagAppIaHomeSubTab and "HomeContainer" or nil,
}