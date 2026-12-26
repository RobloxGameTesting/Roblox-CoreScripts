local types = require(script.Parent.types)

return function(data, p)
	local state = data.state
	local router = data.router
	local getChildNavigation = data.getChildNavigation

	local routes = state.routes
	local screenOptions

	while routes do
		local route = routes[state.index]
		local childNavigation = getChildNavigation(route.key)
		screenOptions = router.getScreenOptions(childNavigation, p)

		if not childNavigation then
			break
		end
		getChildNavigation = childNavigation.getChildNavigation
		state = childNavigation.state
		routes = state.routes
		router = childNavigation.router
	end

	return screenOptions
end