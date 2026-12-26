local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local Localization = require(parent.Localization)
local RoactNavigation = require(parent.RoactNavigation)
local React = require(parent.React)

local NavigationTypes = require(AvatarWorkshop.Navigation.NavigationTypes)
local ChipsLayout = require(AvatarWorkshop.Components.Layouts.ChipsLayout)
local getActiveRoute = require(AvatarWorkshop.Navigation.getActiveRoute)
local ScreenTitles = require(AvatarWorkshop.Constants.ScreenTitles)

local useLocalization = Localization.Hooks.useLocalization

local function ChipsNavigatorView(props)
	local activeRoute = getActiveRoute(props.navigation)

	local routes = props.navigation.state.routes
	local localization = useLocalization(ScreenTitles)
	local chips = {}
	for _, route in routes do
		table.insert(chips, { id = route.key, text = localization[route.routeName] })
	end

	local onChipActivated = React.useCallback(function(key)
		for _, route in routes do
			if route.key == key then
				props.navigation.navigate(route.routeName)
				return
			end
		end
	end, { props.navigation, routes })

	return React.createElement(ChipsLayout, {
		chips = chips,
		activeChipId = activeRoute.key,
		onChipActivated = onChipActivated,
	}, {
		Content = React.createElement(RoactNavigation.RobloxSwitchView, props),
	})
end

return ChipsNavigatorView