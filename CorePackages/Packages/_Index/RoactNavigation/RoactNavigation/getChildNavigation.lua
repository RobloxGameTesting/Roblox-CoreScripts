-- 7 of 7 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local Packages = script.Parent.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object
local getEventManager = require(script.Parent.getEventManager)
local getChildRouter = require(script.Parent.getChildRouter)
local getNavigationActionCreators = require(script.Parent.routers.getNavigationActionCreators)
local getChildrenNavigationCache = require(script.Parent.getChildrenNavigationCache)

local function createParamGetter(route) -- 2 equivalent calls inferred from this helper
	return function(paramName, defaultValue)
		local params = route.params

		if params and params[paramName] ~= nil then
			return params[paramName]
		end
		return defaultValue
	end
end

local function getChildNavigation(navigation, childKey, getCurrentParentNavigation)
	local children = getChildrenNavigationCache(navigation)

	local childRouteIndex = Array.findIndex(navigation.state.routes, function(route)
		return route.key == childKey
	end)

	if childRouteIndex < 1 then
		return nil
	end
	local childRoute = navigation.state.routes[childRouteIndex]

	local requestedChild = children[childKey]

	if requestedChild and requestedChild.state == childRoute then
		return requestedChild
	end

	local childRouter = getChildRouter(navigation.router, childRoute.routeName)

	local focusedGrandChildRoute
	if childRoute.routes and type(childRoute.index) == "number" then
		focusedGrandChildRoute = childRoute.routes[childRoute.index]
	end

	local childRouterActionCreators = childRouter
		and childRouter.getActionCreators(focusedGrandChildRoute, childRoute.key)
		or {}

	local actionCreators = Object.assign(
		if navigation.actions then table.clone(navigation.actions) else {},
		navigation.router.getActionCreators(childRoute, navigation.state.key) or {},
		childRouterActionCreators or {},
		getNavigationActionCreators(childRoute) or {}
	)

	local actionHelpers = {}
	for actionName, actionCreator in actionCreators do
		actionHelpers[actionName] = function(...)
			local action = actionCreator(...)
			return navigation.dispatch(action)
		end
	end

	local isFirstRouteInParent = true

	local parentNavigation = getCurrentParentNavigation()

	if parentNavigation then
		isFirstRouteInParent = Array.indexOf(parentNavigation.state.routes, childRoute) == 1
	end

	if requestedChild and requestedChild.isFirstRouteInParent() == isFirstRouteInParent then
		local child
		child = Object.assign(table.clone(requestedChild), actionHelpers, {
			state = childRoute,
			router = childRouter,
			actions = actionCreators,
			getParam = createParamGetter(childRoute), -- inferred equivalent call
			getChildNavigation = function(childKey2)
				return getChildNavigation(child, childKey2, function()
					local nav = getCurrentParentNavigation()
					return if nav then nav.getChildNavigation(childKey) else nil
				end)
			end,
		})

		children[childKey] = child

		return child
	end

	local childSubscriber = getEventManager(childKey)

	local child
	child = Object.assign(table.clone(actionHelpers), {
		state = childRoute,
		router = childRouter,
		actions = actionCreators,
		getParam = createParamGetter(childRoute), -- inferred equivalent call
		getChildNavigation = function(childKey2)
			return getChildNavigation(child, childKey2, function()
				local nav = getCurrentParentNavigation()
				return if nav then nav.getChildNavigation(childKey) else nil
			end)
		end,
		isFocused = function(): boolean
			local currentNavigation = getCurrentParentNavigation()
			if not currentNavigation then
				return false
			end

			if not currentNavigation.isFocused() then
				return false
			end

			local state = currentNavigation.state
			local routes = state.routes
			local index = state.index

			return routes[index].key == childKey
		end,

		isFirstRouteInParent = function()
			return isFirstRouteInParent
		end,
		dispatch = navigation.dispatch,
		getScreenProps = navigation.getScreenProps,

		_dangerouslyGetParent = getCurrentParentNavigation,
		addListener = childSubscriber.addListener,
		emit = childSubscriber.emit,
	})

	children[childKey] = child

	return child
end

return getChildNavigation