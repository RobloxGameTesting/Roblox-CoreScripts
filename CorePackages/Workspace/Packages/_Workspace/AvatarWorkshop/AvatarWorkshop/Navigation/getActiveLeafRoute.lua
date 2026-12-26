local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")

local NavigationTypes = require(AvatarWorkshop.Navigation.NavigationTypes)

local function getActiveLeafRoute(p)
	local route = p.routes[p.index]
	while route.routes and route.index do
		route = route.routes[route.index]
	end
	return route
end

return getActiveLeafRoute