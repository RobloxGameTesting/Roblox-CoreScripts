-- 3 of 3 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local root = script.Parent.Parent
local invariant = require(root.utils.invariant)
local isValidScreenComponent = require(root.utils.isValidScreenComponent)

local function getScreenComponent(routeConfig) -- 1 equivalent call inferred from this helper
	if not routeConfig then
		return nil
	end

	if type(routeConfig) == "table" and routeConfig.screen then
		return routeConfig.screen
	end

	return routeConfig
end

return function(routeConfigs)
	invariant(next(routeConfigs) ~= nil, "Please specify at least one route when configuring a navigator.")

	for routeName, routeConfig in routeConfigs do
		local screenComponent = getScreenComponent(routeConfig) -- inferred equivalent call
		local tableRouteConfig = type(routeConfig) == "table"
		invariant(
			isValidScreenComponent(screenComponent) or tableRouteConfig and type(routeConfig.getScreen) == "function",
			"The component for route '%s' must be a Roact component or table with 'getScreen'. For example:\n\nlocal MyScreen = require(script.Parent.MyScreen)\n...\n%s = MyScreen,\n}\n\nYou can also use a navigator:\n\nlocal MyNavigator = require(script.Parent.MyNavigator)\n...\n%s = MyNavigator,\n}",
			routeName,
			routeName,
			routeName
		)

		if tableRouteConfig then
			invariant(
				routeConfig.screen == nil or routeConfig.getScreen == nil,
				"Route '%s' should declare a screen or a getScreen, not both.",
				routeName
			)
		end
	end

	return routeConfigs
end