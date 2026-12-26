-- 13 of 14 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there; others: resetChildRoute

local Root = script.Parent.Parent
local Packages = Root.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object

local NavigationActions = require(Root.NavigationActions)
local BackBehavior = require(Root.BackBehavior)
local getScreenForRouteName = require(script.Parent.getScreenForRouteName)
local createConfigGetter = require(script.Parent.createConfigGetter)
local validateRouteConfigMap = require(script.Parent.validateRouteConfigMap)
local validateRouteConfigArray = require(script.Parent.validateRouteConfigArray)
local invariant = require(Root.utils.invariant)
local StackActions = require(Root.routers.StackActions)
local SwitchActions = require(script.Parent.SwitchActions)
local pathUtils = require(script.Parent.pathUtils)
local createPathParser = pathUtils.createPathParser

local function defaultActionCreators()
	return {}
end

local function mapToRouteName(items)
	local key = next(items)
	return key
end

local function foldToRoutes(routes, element)
	local routeName, value = next(element)
	routes[routeName] = value
	return routes
end

return function(routeArray, config)
	validateRouteConfigArray(routeArray)
	config = config or {}
	local routeConfigs = validateRouteConfigMap(Array.reduce(routeArray, foldToRoutes, {}))

	local order = config.order or Array.map(routeArray, mapToRouteName)

	local getCustomActionCreators = config.getCustomActionCreators or defaultActionCreators

	local initialRouteParams = config.initialRouteParams
	local initialRouteName = config.initialRouteName or order[1]
	local backBehavior = config.backBehavior or BackBehavior.None

	local resetOnBlur = true
	if config.resetOnBlur ~= nil then
		resetOnBlur = config.resetOnBlur
	end

	local initialRouteIndex = Array.indexOf(order, initialRouteName)
	if initialRouteIndex < 1 then
		local availableRouteNames = table.concat(
			Array.map(order, function(p)
				return ('"%s"'):format(p)
			end),
			", "
		)

		error(("Invalid initialRouteName '%s'. Should be one of %s"):format(initialRouteName, availableRouteNames), 2)
	end

	local childRouters = {}
	for _, routeName in order do
		local screen = getScreenForRouteName(routeConfigs, routeName)
		if type(screen) == "table" and screen.router then
			childRouters[routeName] = screen.router
		else
			childRouters[routeName] = false
		end
	end

	local function getParamsForRoute(routeName, params) -- 1 equivalent call inferred from this helper
		local routeConfig = routeConfigs[routeName]
		if type(routeConfig) == "table" and routeConfig.params then
			if params then
				return (Object.assign(table.clone(routeConfig.params), params))
			end
			return table.clone(routeConfig.params)
		end
		return params
	end

	local pathParser = createPathParser(childRouters, routeConfigs, config)
	local getPathAndParamsForRoute = pathParser.getPathAndParamsForRoute
	local getActionForPathAndParams = pathParser.getActionForPathAndParams

	local function resetChildRoute(routeName)
		local initialRouteParams2 = if routeName == initialRouteName then initialRouteParams else nil
		local params = getParamsForRoute(routeName, initialRouteParams2) -- inferred equivalent call
		local childRouter = childRouters[routeName]
		if childRouter then
			local result = NavigationActions.init()
			return Object.assign(table.clone(childRouter.getStateForAction(result)), {
				key = routeName,
				routeName = routeName,
				params = params,
			})
		end

		return {
			key = routeName,
			routeName = routeName,
			params = params,
		}
	end

	local function getNextState(action, prevState, possibleNextState)
		local nextState = possibleNextState

		if prevState and possibleNextState and prevState.index ~= possibleNextState.index and resetOnBlur then
			local prevRouteName = prevState.routes[prevState.index].routeName
			local nextRoutes = table.clone(possibleNextState.routes)
			nextRoutes[prevState.index] = resetChildRoute(prevRouteName)
			nextState = Object.assign(table.clone(possibleNextState), { routes = nextRoutes })
		end

		if backBehavior ~= BackBehavior.History or prevState and nextState and nextState.index == prevState.index then
			return nextState
		end

		local nextRouteKeyHistory = if prevState then prevState.routeKeyHistory else {}

		if action.type == NavigationActions.Navigate then
			local keyToAdd = nextState.routes[nextState.index].key
			nextRouteKeyHistory = Array.filter(nextRouteKeyHistory, function(p)
				return p ~= keyToAdd
			end)
			table.insert(nextRouteKeyHistory, keyToAdd)
		elseif action.type == NavigationActions.Back then
			nextRouteKeyHistory = table.clone(nextRouteKeyHistory)
			table.remove(nextRouteKeyHistory, #nextRouteKeyHistory)
		end

		return Object.assign(table.clone(nextState), { routeKeyHistory = nextRouteKeyHistory })
	end

	local function getInitialState()
		local routes = Array.map(order, resetChildRoute)
		local initialState = {
			routes = routes,
			index = initialRouteIndex,
		}

		if backBehavior == BackBehavior.History then
			local initialKey = routes[initialRouteIndex].key
			initialState.routeKeyHistory = { initialKey }
		end

		return initialState
	end

	local SwitchRouter = {
		childRouters = childRouters,
		getActionCreators = function(a, b)
			return getCustomActionCreators(a, b)
		end,
		getScreenOptions = createConfigGetter(routeConfigs, config.defaultNavigationOptions),
	}

	function SwitchRouter.getStateForAction(action, inputState)
		local prevState = if inputState then table.clone(inputState) else nil
		local state = inputState or getInitialState()
		local activeChildIndex = state.index

		if action.type == NavigationActions.Init then
			local params = action.params
			if params then
				state.routes = Array.map(state.routes, function(route)
					local initialParams = route.routeName == initialRouteName and initialRouteParams or {}
					return Object.assign(table.clone(route), {
						params = if route.params
							then Object.assign(table.clone(route.params), params, initialParams)
							else Object.assign(table.clone(params), initialParams),
					})
				end)
			end
		end

		if action.type == SwitchActions.JumpTo and (action.key == nil or action.key == state.key) then
			local params = action.params
			local index = Array.findIndex(state.routes, function(route)
				return route.routeName == action.routeName
			end)

			if index < 1 then
				error(
					("There is no route named '%s' in the navigator with the key '%s'.\n"):format(
						action.routeName,
						action.key
					) .. "Must be one of: " .. table.concat(
						Array.map(state.routes, function(route)
							return route.routeName
						end),
						","
					)
				)
			end

			local routes = state.routes
			if params then
				return state.routes.map(function(route, i)
					if i == index then
						return Object.assign(table.clone(route), {
							params = Object.assign(table.clone(route.params), params),
						})
					end

					return route
				end)
			end

			return getNextState(
				action,
				prevState,
				Object.assign(table.clone(state), {
					routes = routes,
					index = index,
				})
			)
		end

		local activeChildLastState = state.routes[state.index]
		local activeChildRouter = childRouters[order[state.index]]

		if activeChildRouter then
			local activeChildState = activeChildRouter.getStateForAction(action, activeChildLastState)
			if not activeChildState and inputState then
				return nil
			end
			if activeChildState and activeChildState ~= activeChildLastState then
				local routes = table.clone(state.routes)
				routes[state.index] = activeChildState
				return getNextState(action, prevState, Object.assign(table.clone(state), { routes = routes }))
			end
		end

		local isBackEligible = action.key == nil or action.key == activeChildLastState.key

		if action.type == NavigationActions.Back then
			if isBackEligible and backBehavior == BackBehavior.InitialRoute then
				activeChildIndex = initialRouteIndex
			elseif isBackEligible and backBehavior == BackBehavior.Order then
				activeChildIndex = math.max(1, activeChildIndex - 1)
			elseif isBackEligible and backBehavior == BackBehavior.History and #state.routeKeyHistory > 1 then
				local routeKey = state.routeKeyHistory[#state.routeKeyHistory - 1]
				activeChildIndex = Array.indexOf(order, routeKey)
			end
		end

		local didNavigate = false

		if action.type == NavigationActions.Navigate then
			didNavigate = Array.find(order, function(childId, i): boolean
				if childId == action.routeName then
					activeChildIndex = i
					return true
				end
				return false
			end) ~= nil

			if didNavigate then
				local childState = state.routes[activeChildIndex]
				local childRouter = childRouters[action.routeName]
				local newChildState = childState

				if action.action and childRouter then
					local childStateUpdate = childRouter.getStateForAction(action.action, childState)
					if childStateUpdate then
						newChildState = childStateUpdate
					end
				end

				if action.params then
					newChildState = Object.assign(table.clone(newChildState), {
						params = if action.params == Object.None
							then Object.None
							elseif newChildState.params
							then Object.assign(table.clone(newChildState.params), action.params)
							else table.clone(action.params),
					})
				end

				if newChildState ~= childState then
					local routes = table.clone(state.routes)
					routes[activeChildIndex] = newChildState
					local nextState = Object.assign(table.clone(state), {
						routes = routes,
						index = activeChildIndex,
					})
					return getNextState(action, prevState, nextState)
				elseif newChildState == childState and state.index == activeChildIndex and prevState then
					return nil
				end
			end
		end

		if action.type == NavigationActions.SetParams then
			local key = action.key
			local lastRouteIndex = Array.findIndex(state.routes, function(route)
				return route.key == key
			end)

			if lastRouteIndex > 0 then
				local lastRoute = state.routes[lastRouteIndex]

				local params = Object.None
				if action.params ~= Object.None then
					if lastRoute.params and action.params then
						params = Object.assign(table.clone(lastRoute.params), action.params)
					elseif lastRoute.params then
						params = table.clone(lastRoute.params)
					elseif action.params then
						params = table.clone(action.params)
					else
						params = {}
					end
				end
				local routes = table.clone(state.routes)

				routes[lastRouteIndex] = Object.assign(table.clone(lastRoute), { params = params })

				return getNextState(action, prevState, Object.assign(table.clone(state), { routes = routes }))
			end
		end

		if activeChildIndex ~= state.index then
			return getNextState(action, prevState, Object.assign(table.clone(state), { index = activeChildIndex }))
		elseif didNavigate and not inputState then
			return state
		elseif didNavigate then
			return table.clone(state)
		end

		local isActionBackOrPop = action.type == NavigationActions.Back
			or action.type == StackActions.Pop
			or action.type == StackActions.PopToTop
		local sendActionToInactiveChildren = not isActionBackOrPop
			or action.type == NavigationActions.Back and action.key ~= nil

		if sendActionToInactiveChildren then
			local index = state.index
			local routes = state.routes
			Array.find(order, function(childId, key): boolean
				local childRouter = childRouters[childId]
				if key == index then
					return false
				end

				local childState = routes[key]
				if childRouter then
					childState = childRouter.getStateForAction(action, childState)
				end

				if not childState then
					index = key
					return true
				end

				if childState ~= routes[key] then
					routes = table.clone(routes)
					routes[key] = childState
					index = key
					return true
				end

				return false
			end)

			if action.preserveFocus then
				index = state.index
			end

			if index ~= state.index or routes ~= state.routes then
				return getNextState(
					action,
					prevState,
					Object.assign(table.clone(state), {
						index = index,
						routes = routes,
					})
				)
			end
		end

		return state
	end

	function SwitchRouter.getComponentForState(state)
		local activeRoute = state.routes[state.index] or {}
		local routeName = activeRoute.routeName
		invariant(
			routeName,
			"There is no route defined for index '%d'. Check that you passed in a navigation state with a valid tab/screen index.",
			state.index
		)

		local childRouter = childRouters[routeName]

		if childRouter then
			return childRouter.getComponentForState(state.routes[state.index])
		end

		return getScreenForRouteName(routeConfigs, routeName)
	end

	function SwitchRouter.getComponentForRouteName(p)
		return getScreenForRouteName(routeConfigs, p)
	end

	function SwitchRouter.getPathAndParamsForState(state)
		local route = state.routes[state.index]
		return getPathAndParamsForRoute(route)
	end

	function SwitchRouter.getActionForPathAndParams(a, b)
		return getActionForPathAndParams(a, b)
	end

	return SwitchRouter
end