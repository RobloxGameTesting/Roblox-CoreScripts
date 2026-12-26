local Navigation = script:FindFirstAncestor("Navigation")
local types = require(script.Parent.types)
local parent = Navigation.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array

local function isStackRoute(route): boolean -- 1 equivalent call inferred from this helper
	return route.index ~= nil and route.routes ~= nil and route.isTransitioning ~= nil
end

local function getActiveRoutes(route)
	local activeRoutes = {}

	if route == nil then
		return activeRoutes
	end

	if route.key or route.routeName then
		table.insert(activeRoutes, route)
	end

	if route.routes and route.index ~= nil then
		local routes = route.routes
		local index = route.index
		if isStackRoute(route) then -- inferred equivalent call
			for i = 1, index - 1 do
				local route2 = routes[i]
				activeRoutes = Array.concat(activeRoutes, getActiveRoutes(route2))
			end
		end

		local route2 = routes[index]
		activeRoutes = Array.concat(activeRoutes, getActiveRoutes(route2))
	end
	return activeRoutes
end

return getActiveRoutes