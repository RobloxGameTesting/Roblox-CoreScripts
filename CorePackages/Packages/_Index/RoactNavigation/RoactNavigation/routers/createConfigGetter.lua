-- 2 of 3 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there; others: the main chunk

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local LuauPolyfill = require(parent3.LuauPolyfill)
local Object = LuauPolyfill.Object

local getScreenForRouteName = require(parent.getScreenForRouteName)
local validateScreenOptions = require(parent.validateScreenOptions)
local invariant = require(parent2.utils.invariant)

local function applyConfig(configurer, navigationOptions, configProps)
	navigationOptions = navigationOptions or {}

	local configurerType = type(configurer)
	if configurerType == "function" then
		return Object.assign(
			{},
			navigationOptions,
			configurer(Object.assign(table.clone(configProps), {
				navigationOptions = navigationOptions,
			}))
		)
	elseif configurerType == "table" then
		return Object.assign(table.clone(navigationOptions), configurer)
	end
	return navigationOptions
end

return function(routeConfigs, navigatorScreenConfig)
	return function(navigation, screenProps)
		screenProps = screenProps or {}
		local route = navigation.state

		invariant(type(route.routeName) == "string", "Cannot get config because the route does not have a routeName.")

		local component = getScreenForRouteName(routeConfigs, route.routeName)
		local routeConfig = routeConfigs[route.routeName]

		local routeScreenConfig
		if routeConfig ~= component then
			routeScreenConfig = routeConfig.navigationOptions
		end

		local componentScreenConfig = if type(component) == "table" then component.navigationOptions else {}

		local configOptions = {
			navigation = navigation,
			screenProps = screenProps,
		}

		local outputConfig = applyConfig(navigatorScreenConfig, {}, configOptions)
		outputConfig = applyConfig(componentScreenConfig, outputConfig, configOptions)
		outputConfig = applyConfig(routeScreenConfig, outputConfig, configOptions)

		validateScreenOptions(outputConfig, route)
		return outputConfig
	end
end