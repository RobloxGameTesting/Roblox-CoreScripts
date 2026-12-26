local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Navigation = require(parent.Navigation)
local AppNavBar = require(parent.AppNavBar)
local AppTabBarRodux = require(parent.AppTabBarRodux)
local useStore = require(parent.RoactUtils).Hooks.RoactRodux.useStore

local SetTabBarVisible = AppTabBarRodux.Actions.SetTabBarVisible

local function useManageBuildNavBarVisibility(p, routeName: string)
	local store = useStore()
	local navigationFocus = Navigation.useNavigationFocus()
	local state = p.state
	local tabBarVisible = AppNavBar.useNavBarPlacement() ~= AppNavBar.Placement.Bottom
		or state.routes[state.index].routeName == routeName

	React.useEffect(function()
		if navigationFocus and store:getState().TabBarVisible ~= tabBarVisible then
			AppNavBar.AppNavTelemetry.logVisibilityStart(tabBarVisible)
			store:dispatch(SetTabBarVisible(tabBarVisible))
		end
	end, { store, navigationFocus, tabBarVisible })
end

return useManageBuildNavBarVisibility