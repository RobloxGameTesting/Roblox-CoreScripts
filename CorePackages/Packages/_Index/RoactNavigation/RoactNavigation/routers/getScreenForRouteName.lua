-- 2 of 2 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local root = script.Parent.Parent
local Packages = root.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object
local invariant = require(root.utils.invariant)
local isValidScreenComponent = require(root.utils.isValidScreenComponent)

return function(routeConfigs, routeName)
	local routeConfig = routeConfigs[routeName]

	if routeConfig == nil then
		local possibleRoutes = Array.map(Object.keys(routeConfigs), function(p)
			return ("'%s'"):format(p)
		end)

		local message = ("There is no route defined for key %s.\nMust be one of: %s"):format(
			routeName,
			table.concat(possibleRoutes, ",")
		)
		error(message, 2)
	end

	local routeConfigType = type(routeConfig)

	if routeConfigType == "table" then
		if routeConfig.screen ~= nil then
			invariant(
				isValidScreenComponent(routeConfig.screen),
				"screen for key '%s' must be a valid Roact component.",
				routeName
			)
			return routeConfig.screen
		elseif type(routeConfig.getScreen) == "function" then
			local screen = routeConfig.getScreen()
			invariant(
				isValidScreenComponent(screen),
				"The getScreen defined for route '%s' didn't return a valid screen or navigator.\n\nPlease pass it like this:\n%s = {\n    getScreen: function() return MyScreen end\n}",
				routeName,
				routeName
			)
			return screen
		end
	end

	invariant(
		isValidScreenComponent(routeConfig),
		"Value for key '%s' must be a route config table or a valid Roact component.",
		routeName
	)

	return routeConfig
end