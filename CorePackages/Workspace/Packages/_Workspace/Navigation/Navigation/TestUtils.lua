local types = require(script.Parent.types)

local function createMockRouteState(routeName: string, params, routes, isTransitioning: boolean?) -- 3 equivalent calls inferred from this helper
	local mockRouteState = {
		key = routeName,
		routeName = routeName,
		params = params,
		isTransitioning = isTransitioning,
	}
	if routes ~= nil then
		mockRouteState.routes = routes
		mockRouteState.index = #routes
	end
	return mockRouteState
end

local function createMockStackState(routeName: string, routes)
	return createMockRouteState(routeName, nil, routes, false) -- inferred equivalent call
end

local function createMockSwitchState(routeName: string, routes)
	return createMockRouteState(routeName, nil, routes) -- inferred equivalent call
end

local function createMockScreenState(routeName: string, params)
	return createMockRouteState(routeName, params) -- inferred equivalent call
end

local function createMockNavigationObject(state)
	return {
		state = state,
		dispatch = function(): boolean
			return true
		end,
		getParam = function(...) end,

		addListener = function(_, _)
			return { remove = function() end }
		end,
		isFocused = function() end,
		getChildNavigation = function(_)
			return nil
		end,
		router = {
			getScreenOptions = function(_, _)
				return {}
			end,
			getStateForAction = function(_, p)
				return p
			end,
			getComponentForRouteName = function(_)
				return function()
					return nil
				end
			end,
			getActionCreators = function()
				return {}
			end,
			childRouters = {},
		},
		_dangerouslyGetParent = function()
			return nil
		end,
	}
end

return {
	createMockStackState = createMockStackState,
	createMockSwitchState = createMockSwitchState,
	createMockScreenState = createMockScreenState,
	createMockNavigationObject = createMockNavigationObject,
}