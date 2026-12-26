-- 8 of 8 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local root = script.Parent.Parent
local Packages = root.Parent
local React = require(Packages.React)
local LuauPolyfill = require(Packages.LuauPolyfill)
local Object = LuauPolyfill.Object
local Array = LuauPolyfill.Array
local invariant = require(root.utils.invariant)
local NavigationFocusEvents = require(root.views.NavigationFocusEvents)

return function(navigatorViewComponent, router, navigationConfig)
	local Navigator = React.Component:extend("Navigator")

	Navigator.router = router
	Navigator.navigationOptions = navigationConfig.navigationOptions

	function Navigator:init()
		local screenProps = self.props.screenProps

		self.state = {
			descriptors = {},

			transitioningDescriptors = {},
			screenProps = screenProps,
		}
	end

	function Navigator.getDerivedStateFromProps(nextProps, prevState)
		local prevDescriptors = prevState.descriptors

		local prevTransitioningDescriptors = prevState.transitioningDescriptors
		local navigation = nextProps.navigation
		local screenProps = nextProps.screenProps

		invariant(
			navigation ~= nil,
			"The navigation prop is missing for this navigator. In react-navigation v3 and v4 you must set up your app container directly. More info: https://reactnavigation.org/docs/en/app-containers.html"
		)

		local routes = navigation.state.routes

		invariant(
			type(routes) == "table",
			'No "routes" found in navigation state. Did you try to pass the navigation prop of a React component to a Navigator child? See https://reactnavigation.org/docs/en/custom-navigators.html#navigator-navigation-prop'
		)

		local descriptors = Array.reduce(routes, function(descriptors, route)
			if
				prevDescriptors
				and prevDescriptors[route.key]
				and route == prevDescriptors[route.key].state
				and screenProps == prevState.screenProps
			then
				descriptors[route.key] = prevDescriptors[route.key]
			else
				local function getComponent()
					return router.getComponentForRouteName(route.routeName)
				end

				local childNavigation = navigation.getChildNavigation(route.key)
				local options = router.getScreenOptions(childNavigation, screenProps)

				descriptors[route.key] = {
					key = route.key,
					getComponent = getComponent,
					options = options,
					state = route,
					navigation = childNavigation,
				}
			end

			return descriptors
		end, {})

		local transitioningDescriptors = {}

		if navigation.state.isTransitioning then
			transitioningDescriptors = Object.assign(
				{},
				prevTransitioningDescriptors,
				prevDescriptors,
				Array.reduce(routes, function(filteredDescriptors, route)
					filteredDescriptors[route.key] = Object.None
					return filteredDescriptors
				end, {})
			)
		end

		return {
			descriptors = descriptors,
			transitioningDescriptors = transitioningDescriptors,
			screenProps = screenProps,
		}
	end

	function Navigator:render()
		local navigation = self.props.navigation
		local screenProps = self.state.screenProps
		local descriptors = self.state.descriptors

		local transitioningDescriptors = self.state.transitioningDescriptors

		return React.createElement(React.Fragment, {}, {
			Events = React.createElement(NavigationFocusEvents, {
				navigation = navigation,
				onEvent = function(target, type_, data)
					if descriptors[target] then
						descriptors[target].navigation.emit(type_, data)
					elseif transitioningDescriptors[target] then
						transitioningDescriptors[target].navigation.emit(type_, data)
					end
				end,
			}),
			View = React.createElement(
				navigatorViewComponent,
				Object.assign(table.clone(self.props), {
					screenProps = screenProps,
					navigation = navigation,
					navigationConfig = navigationConfig,
					descriptors = descriptors,
				})
			),
		})
	end

	return Navigator
end