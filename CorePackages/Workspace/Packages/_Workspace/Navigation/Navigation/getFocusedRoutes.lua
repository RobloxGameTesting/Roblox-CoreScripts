local Navigation = script:FindFirstAncestor("Navigation")
local types = require(script.Parent.types)
local parent = Navigation.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array

local function getFocusedRoutes(route)
	local focusedRoutes = {}

	if route == nil then
		return focusedRoutes
	end

	if route.key or route.routeName then
		table.insert(focusedRoutes, route)
	end

	if route.routes and route.index ~= nil then
		local routes = route.routes
		local index = route.index

		local route2 = routes[index]
		focusedRoutes = Array.concat(focusedRoutes, getFocusedRoutes(route2))
	end
	return focusedRoutes
end

return getFocusedRoutes