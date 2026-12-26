local types = require(script.Parent.types)

local function getCurrentNavigationState(route)
	if route.routes and route.index then
		return getCurrentNavigationState(route.routes[route.index])
	end
	return route
end
return getCurrentNavigationState