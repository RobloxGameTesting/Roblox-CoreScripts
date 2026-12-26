local Navigation = script:FindFirstAncestor("Navigation")
local parent = Navigation.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array

local getFocusedRoutes = require(Navigation.getFocusedRoutes)
local types = require(script.Parent.types)

local function getRouteIsFocused(p, routeName: string): boolean
	return Array.find(getFocusedRoutes(p), function(focusedRoute)
		return focusedRoute.routeName == routeName
	end) ~= nil
end

return getRouteIsFocused