local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local RoactNavigation = require(parent.RoactNavigation)
local React = require(parent.React)

local NavigationTypes = require(AvatarWorkshop.Navigation.NavigationTypes)
local TabsLayout = require(AvatarWorkshop.Components.Layouts.TabsLayout)
local getActiveRoute = require(AvatarWorkshop.Navigation.getActiveRoute)
local ScreenTitles = require(AvatarWorkshop.Constants.ScreenTitles)

local useLocalization = Localization.Hooks.useLocalization

local function TabsNavigatorView(props)
	local activeRoute = getActiveRoute(props.navigation)

	local routes = props.navigation.state.routes
	local localization = useLocalization(ScreenTitles)
	local tabs = {}
	for _, route in routes do
		table.insert(tabs, { id = route.key, text = localization[route.routeName] })
	end

	local onTabActivated = React.useCallback(function(key)
		for _, route in routes do
			if route.key == key then
				props.navigation.navigate(route.routeName)
				return
			end
		end
	end, { props.navigation, routes })

	local key = props.navigation.state.key
	local testId = if key then `--avatar-workshop-tabs-{key}` else "--avatar-workshop-tabs"

	return React.createElement(TabsLayout, {
		tabs = tabs,
		activeTabId = activeRoute.key,
		onTabActivated = onTabActivated,
		testId = testId,
	}, {
		Content = React.createElement(RoactNavigation.RobloxSwitchView, props),
	})
end

return TabsNavigatorView