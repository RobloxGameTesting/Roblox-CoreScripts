local Navigation = script:FindFirstAncestor("Navigation")
local parent = Navigation.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array

local getActiveRoutes = require(Navigation.getActiveRoutes)
local types = require(script.Parent.types)

local function getRouteIsActive(p, routeName: string): boolean
	return Array.find(getActiveRoutes(p), function(activeRoute)
		return activeRoute.routeName == routeName
	end) ~= nil
end

return getRouteIsActive