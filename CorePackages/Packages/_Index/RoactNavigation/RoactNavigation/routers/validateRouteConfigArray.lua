-- 2 of 2 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local invariant = require(script.Parent.Parent.utils.invariant)
local isValidScreenComponent = require(script.Parent.Parent.utils.isValidScreenComponent)

return function(routeConfigs)
	invariant(type(routeConfigs) == "table", "routeConfigs must be an array table")

	for index, route in routeConfigs do
		invariant(
			type(index) == "number",
			("routeConfigs must be an array table (found non-number key %q of type %q)"):format(index, type(index))
		)
		local routeName, routeConfig = next(route)
		invariant(
			next(route, routeName) == nil,
			("only one route must be defined in each entry (found multiple at index %d)"):format(index)
		)
		local configIsTable = type(routeConfig) == "table"
		local screenConfig = if configIsTable then routeConfig else {}
		invariant(
			isValidScreenComponent(configIsTable and routeConfig.screen or routeConfig)
				or type(screenConfig.getScreen) == "function" and isValidScreenComponent(screenConfig.getScreen()),
			"The component for route '%s' must be a Roact Function/Stateful component or table with 'getScreen'.getScreen function must return Roact Function/Stateful component.",
			routeName
		)

		invariant(
			screenConfig.screen == nil or screenConfig.getScreen == nil,
			"Route '%s' should provide 'screen' or 'getScreen', but not both.",
			routeName
		)
	end

	invariant(#routeConfigs > 0, "Please specify at least one route when configuring a navigator.")

	return routeConfigs
end