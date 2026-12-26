-- 16 of 16 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local root = script.Parent.Parent
local Packages = root.Parent

local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object

local NavigationActions = require(root.NavigationActions)
local StackActions = require(script.Parent.StackActions)
local KeyGenerator = require(root.utils.KeyGenerator)
local StateUtils = require(root.StateUtils)
local getScreenForRouteName = require(script.Parent.getScreenForRouteName)
local createConfigGetter = require(script.Parent.createConfigGetter)
local validateRouteConfigArray = require(script.Parent.validateRouteConfigArray)
local validateRouteConfigMap = require(script.Parent.validateRouteConfigMap)
local invariant = require(root.utils.invariant)
local pathUtils = require(script.Parent.pathUtils)
local createPathParser = pathUtils.createPathParser

local CHILD_IS_SCREEN = require(script.Parent["ChildIsScreenRouterSymbol.roblox"])

local function defaultActionCreators()
	return {}
end

local function behavesLikePushAction(action): boolean -- 3 equivalent calls inferred from this helper
	return action.type == NavigationActions.Navigate or action.type == StackActions.Push
end

local function isResetToRootStack(action): boolean -- 1 equivalent call inferred from this helper
	return action.type == StackActions.Reset and action.key == nil
end

local function mapToRouteName(items)
	local key = next(items)
	return key
end

local function foldToRoutes(routes, element, _index)
	local routeName, value = next(element)
	routes[routeName] = value
	return routes
end

return function(routeArray, config)
	validateRouteConfigArray(routeArray)
	config = config or {}
	local routeConfigs = validateRouteConfigMap(Array.reduce(routeArray, foldToRoutes, {}))

	local routeNames = config.order or Array.map(routeArray, mapToRouteName)

	local childRouters = {}

	for _, routeName in routeNames do
		local routeConfig = routeConfigs[routeName]
		local screen = if type(routeConfig) == "table" and routeConfig.screen then routeConfig.screen else routeConfig
		if type(screen) == "table" and screen.router then
			childRouters[routeName] = screen.router
		else
			childRouters[routeName] = CHILD_IS_SCREEN
		end
	end

	local initialRouteParams = config.initialRouteParams
	local getCustomActionCreators = config.getCustomActionCreators or defaultActionCreators

	local initialRouteName = config.initialRouteName or routeNames[1]

	local initialChildRouter = childRouters[initialRouteName]

	local initialRouteIndex = Array.indexOf(routeNames, initialRouteName)

	if initialRouteIndex < 1 then
		local availableRouteStr = ""
		for _, name in routeNames do
			availableRouteStr ..= name .. ","
		end

		error(
			string.format("Invalid initialRouteName '%s'. Must be one of [%s]", initialRouteName, availableRouteStr),
			2
		)
	end

	local function getInitialState(action)
		local route = {}
		local childRouter = childRouters[action.routeName]
		if behavesLikePushAction(action) and childRouter ~= nil then -- inferred equivalent call
			local childState = {}

			if childRouter ~= CHILD_IS_SCREEN then
				local childAction = action.action or NavigationActions.init({ params = action.params })
				childState = childRouter.getStateForAction(childAction)
			end

			return {
				key = "StackRouterRoot",
				isTransitioning = false,
				index = 1,
				routes = {
					Object.assign({ params = action.params }, childState, {
						key = action.key or KeyGenerator.generateKey(),
						routeName = action.routeName,
					}),
				},
			}
		end

		if initialChildRouter ~= nil and initialChildRouter ~= CHILD_IS_SCREEN then
			route = initialChildRouter.getStateForAction(NavigationActions.navigate({
				routeName = initialRouteName,
				params = initialRouteParams,
			}))
		end

		local initialRouteConfig = routeConfigs[initialRouteName]

		local initialRouteConfigParams = type(initialRouteConfig) == "table" and initialRouteConfig.params

		local params = (initialRouteConfigParams or route.params or action.params or initialRouteParams)
			and Object.assign(
				if initialRouteConfigParams then table.clone(initialRouteConfigParams) else {},
				route.params or {},
				action.params or {},
				initialRouteParams or {}
			)

		local initialRouteKey = config.initialRouteKey
		route = Object.assign(table.clone(route), {
			params = params,
			routeName = initialRouteName,
			key = action.key or initialRouteKey or KeyGenerator.generateKey(),
		})

		return {
			key = "StackRouterRoot",
			isTransitioning = false,
			index = 1,
			routes = { route },
		}
	end

	local function getParamsForRouteAndAction(routeName, action)
		if action.params == Object.None then
			return nil
		end

		local routeConfig = routeConfigs[routeName]

		if type(routeConfig) == "table" and routeConfig.params then
			return Object.assign(table.clone(routeConfig.params), action.params)
		end
		if action.params then
			return Object.assign({}, action.params)
		end
		return nil
	end

	local pathParser = createPathParser(childRouters, routeConfigs, config)
	local getPathAndParamsForRoute = pathParser.getPathAndParamsForRoute
	local getActionForPathAndParams = pathParser.getActionForPathAndParams

	local strippedChildRouters = {}
	for routerName, router in childRouters do
		if router ~= CHILD_IS_SCREEN then
			strippedChildRouters[routerName] = router
		end
	end

	local StackRouter = {
		childRouters = strippedChildRouters,
		_CHILD_IS_SCREEN = CHILD_IS_SCREEN,
	}

	function StackRouter.getComponentForState(state)
		local activeChildRoute = state.routes[state.index] or {}
		local routeName = activeChildRoute.routeName
		invariant(
			routeName,
			"There is no route defined for index '%d'. Make sure that you passed in a navigation state with a valid stack index.",
			state.index
		)

		local childRouter = childRouters[routeName]

		if childRouter ~= nil and childRouter ~= CHILD_IS_SCREEN then
			return childRouters[routeName].getComponentForState(activeChildRoute)
		end

		return getScreenForRouteName(routeConfigs, routeName)
	end

	function StackRouter.getComponentForRouteName(p)
		return getScreenForRouteName(routeConfigs, p)
	end

	function StackRouter.getActionCreators(route, navStateKey)
		return Object.assign(table.clone(getCustomActionCreators(route, navStateKey)), {
			pop = function(n, params)
				return StackActions.pop(Object.assign({ n = n }, params or {}))
			end,
			popToTop = function(p)
				return StackActions.popToTop(p)
			end,
			push = function(routeName, params, action)
				return StackActions.push({
					routeName = routeName,
					params = params,
					action = action,
				})
			end,
			replace = function(replaceWith, params, action, newKey)
				if type(replaceWith) == "string" then
					return StackActions.replace({
						routeName = replaceWith,
						params = params,
						action = action,
						key = route.key,
						newKey = newKey,
					})
				end

				invariant(type(replaceWith) == "table", "replaceWith must be a table or string")
				invariant(params == nil, "params must not be provided to .replace() when specifying a table")
				invariant(action == nil, "Child action must not be provided to .replace() when specifying a table")
				invariant(newKey == nil, "newKey must not be provided to .replace() when specifying a table")

				return StackActions.replace(replaceWith)
			end,
			reset = function(actions, index)
				local resetIndex = index
				if index == nil then
					resetIndex = #actions
				end

				return StackActions.reset({
					actions = actions,
					index = resetIndex,
					key = navStateKey,
				})
			end,
			dismiss = function()
				return NavigationActions.back({ key = navStateKey })
			end,
		})
	end

	function StackRouter.getStateForAction(action, state)
		if not state then
			return getInitialState(action)
		end

		local activeChildRoute = state.routes[state.index]
		if not isResetToRootStack(action) and action.type ~= NavigationActions.Navigate then -- inferred equivalent call
			local activeChildRouter = childRouters[activeChildRoute.routeName]
			if activeChildRouter ~= nil and activeChildRouter ~= CHILD_IS_SCREEN then
				local route = activeChildRouter.getStateForAction(action, activeChildRoute)
				if route ~= nil and route ~= activeChildRoute then
					return StateUtils.replaceAt(
						state,
						activeChildRoute.key,
						route,
						action.type == NavigationActions.SetParams
					)
				end
			end
		elseif action.type == NavigationActions.Navigate then
			for i = #state.routes, 1, -1 do
				local childRoute = state.routes[i]
				local childRouter = childRouters[childRoute.routeName]
				local childAction = action
				if action.routeName == childRoute.routeName and action.action then
					childAction = action.action
				end

				if childRouter ~= nil and childRouter ~= CHILD_IS_SCREEN then
					local nextRouteState = childRouter.getStateForAction(childAction, childRoute)
					if nextRouteState == nil or nextRouteState ~= childRoute then
						local newState = StateUtils.replaceAndPrune(
							state,
							if nextRouteState then nextRouteState.key else childRoute.key,
							nextRouteState or childRoute
						)

						local newTransitioning = state.isTransitioning
						if state.index ~= newState.index then
							newTransitioning = action.immediate ~= true
						end

						return Object.assign(table.clone(newState), {
							isTransitioning = newTransitioning,
						})
					end
				end
			end
		end

		if behavesLikePushAction(action) and childRouters[action.routeName] ~= nil then -- inferred equivalent call
			local childRouter = childRouters[action.routeName]
			invariant(
				action.type ~= StackActions.Push or action.key == nil,
				"StackRouter does not support key on the push action"
			)

			local function findRoute(p): boolean
				return p.routeName == action.routeName
			end
			if action.key then
				findRoute = function(p): boolean
					return p.key == action.key
				end
			end
			local lastRouteIndex = Array.findIndex(state.routes, findRoute)

			if action.type ~= StackActions.Push and lastRouteIndex > 0 then
				if state.index == lastRouteIndex and not action.params then
					return nil
				end

				local routes = Array.slice(state.routes, 1, lastRouteIndex + 1)

				if action.params then
					local route = state.routes[lastRouteIndex]
					routes[lastRouteIndex] = Object.assign(table.clone(route), {
						params = if action.params == Object.None
							then Object.None
							elseif not route.params then table.clone(action.params)
							else Object.assign(table.clone(route.params), action.params),
					})
				end

				local newIsTransitioning = state.isTransitioning
				if state.index ~= lastRouteIndex then
					newIsTransitioning = action.immediate ~= true
				end

				return Object.assign(table.clone(state), {
					isTransitioning = newIsTransitioning,
					index = lastRouteIndex,
					routes = routes,
				})
			end

			local route

			if childRouter ~= CHILD_IS_SCREEN then
				local childAction = action.action
					or NavigationActions.init({
						params = getParamsForRouteAndAction(action.routeName, action),
					})

				route = Object.assign(
					{
						params = getParamsForRouteAndAction(action.routeName, action),
					},
					childRouter.getStateForAction(childAction),
					{
						routeName = action.routeName,
						key = action.key or KeyGenerator.generateKey(),
					}
				)
			else
				route = {
					params = getParamsForRouteAndAction(action.routeName, action),
					routeName = action.routeName,
					key = action.key or KeyGenerator.generateKey(),
				}
			end

			return Object.assign(StateUtils.push(state, route), {
				isTransitioning = action.immediate ~= true,
			})
		end
		if action.type == StackActions.Push and childRouters[action.routeName] == nil then
			return state
		elseif behavesLikePushAction(action) then -- inferred equivalent call
			for childRouterName in childRouters do
				local childRouter = childRouters[childRouterName]

				if childRouter ~= nil and childRouter ~= CHILD_IS_SCREEN then
					local initChildRoute = childRouter.getStateForAction(NavigationActions.init())

					local navigatedChildRoute = childRouter.getStateForAction(action, initChildRoute)

					local routeToPush
					if navigatedChildRoute == nil then
						routeToPush = initChildRoute
					elseif navigatedChildRoute ~= initChildRoute then
						routeToPush = navigatedChildRoute
					end

					if routeToPush then
						local route = Object.assign(table.clone(routeToPush), {
							routeName = childRouterName,
							key = action.key or KeyGenerator.generateKey(),
						})

						return Object.assign(StateUtils.push(state, route), {
							isTransitioning = action.immediate ~= true,
						})
					end
				end
			end
		end

		if action.type == StackActions.PopToTop then
			if action.key and state.key ~= action.key then
				return state
			end

			if state.index > 1 then
				return Object.assign(table.clone(state), {
					isTransitioning = action.immediate ~= true,
					index = 1,
					routes = { state.routes[1] },
				})
			end

			return state
		end

		if action.type == StackActions.Replace then
			local routeIndex = if action.key == nil and #state.routes > 0
				then #state.routes
				else Array.findIndex(state.routes, function(route)
					return route.key == action.key
				end)

			if routeIndex > 0 then
				local childRouter = childRouters[action.routeName]
				local childState = {}

				if childRouter ~= nil and childRouter ~= CHILD_IS_SCREEN then
					local childAction = action.action
						or NavigationActions.init({
							params = getParamsForRouteAndAction(action.routeName, action),
						})

					childState = childRouter.getStateForAction(childAction)
				end

				local routes = table.clone(state.routes)
				routes[routeIndex] = Object.assign(
					{
						params = getParamsForRouteAndAction(action.routeName, action),
					},
					childState,
					{
						routeName = action.routeName,
						key = action.newKey or KeyGenerator.generateKey(),
					}
				)

				return Object.assign(table.clone(state), { routes = routes })
			end
		end

		if
			action.type == StackActions.CompleteTransition
			and (action.key == nil or action.key == state.key)
			and action.toChildKey == state.routes[state.index].key
			and state.isTransitioning
		then
			return Object.assign(table.clone(state), { isTransitioning = false })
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

				return Object.assign(table.clone(state), { routes = routes })
			end
		end

		if action.type == StackActions.Reset then
			if action.key ~= nil and action.key ~= state.key then
				return state
			end

			local newRoutes = if action.actions
				then Array.map(action.actions, function(newStackAction)
					local router = childRouters[newStackAction.routeName]

					local childState = {}

					if router ~= nil and router ~= CHILD_IS_SCREEN then
						local childAction = newStackAction.action
							or NavigationActions.init({
								params = getParamsForRouteAndAction(newStackAction.routeName, newStackAction),
							})

						childState = router.getStateForAction(childAction)
					end

					return Object.assign(
						{
							params = getParamsForRouteAndAction(newStackAction.routeName, newStackAction),
						},
						childState,
						{
							routeName = newStackAction.routeName,
							key = newStackAction.key or KeyGenerator.generateKey(),
						}
					)
				end)
				else {}

			return Object.assign(table.clone(state), {
				routes = newRoutes,
				index = action.index,
			})
		elseif action.type == NavigationActions.Back or action.type == StackActions.Pop then
			local key = action.key
			local n = action.n
			local immediate = action.immediate
			local prune = action.prune

			if action.type == StackActions.Pop and prune == false and key then
				local index = Array.findIndex(state.routes, function(route)
					return route.key == key
				end)

				if index > 0 then
					local count = math.max(index - (n or 1), 1)

					local routes = Array.concat(
						Array.slice(state.routes, 1, count + 1),
						Array.slice(state.routes, index + 1)
					)

					if #routes > 0 then
						return Object.assign(table.clone(state), {
							routes = routes,
							index = #routes,
							isTransitioning = immediate ~= true,
						})
					end
				end
			else
				local backRouteIndex = state.index

				if action.type == StackActions.Pop and n ~= nil then
					backRouteIndex = math.max(2, state.index - n + 1)
				elseif key then
					backRouteIndex = Array.findIndex(state.routes, function(route)
						return route.key == key
					end)
				end

				if backRouteIndex > 1 then
					return Object.assign(table.clone(state), {
						routes = Array.slice(state.routes, 1, backRouteIndex),
						index = backRouteIndex - 1,
						isTransitioning = immediate ~= true,
					})
				end
			end
		end

		local keyIndex = if action.key then StateUtils.indexOf(state, action.key) else nil

		for i = #state.routes, 1, -1 do
			local childRoute = state.routes[i]

			if childRoute.key ~= activeChildRoute.key and (keyIndex == 1 or childRoute.key == action.key) then
				local childRouter = childRouters[childRoute.routeName]
				if childRouter ~= nil and childRouter ~= CHILD_IS_SCREEN then
					local route = childRouter.getStateForAction(action, childRoute)

					if route == nil then
						break
					end

					if route ~= childRoute then
						return StateUtils.replaceAt(
							state,
							childRoute.key,
							route,
							action.preserveFocus
						)
					end
				end
			end
		end

		return state
	end

	function StackRouter.getPathAndParamsForState(state)
		local route = state.routes[state.index]
		return getPathAndParamsForRoute(route)
	end

	function StackRouter.getActionForPathAndParams(a, b)
		return getActionForPathAndParams(a, b)
	end

	StackRouter.getScreenOptions = createConfigGetter(routeConfigs, config.defaultNavigationOptions)

	return StackRouter
end