-- 1 of 1 functions is the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and takes its names from there

return function(navigation, screenProps)
	local state = navigation.state
	local router = navigation.router
	local getChildNavigation = navigation.getChildNavigation

	local activeRoute = state.routes[state.index]
	local activeNavigation = getChildNavigation(activeRoute.key)

	return router.getScreenOptions(activeNavigation, screenProps)
end