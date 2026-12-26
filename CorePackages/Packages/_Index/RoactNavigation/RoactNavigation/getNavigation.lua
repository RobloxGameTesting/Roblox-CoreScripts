-- 3 of 4 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there; others: the main chunk

local parent = script.Parent
local parent2 = parent.Parent
local LuauPolyfill = require(parent2.LuauPolyfill)
local Object = LuauPolyfill.Object

local Events = require(parent.Events)
local getNavigationActionCreators = require(parent.routers.getNavigationActionCreators)
local getChildNavigation = require(parent.getChildNavigation)
local getChildrenNavigationCache = require(parent.getChildrenNavigationCache)

return function(router, state, dispatch, actionSubscribers, getScreenProps, getCurrentNavigation)
	local actions = router.getActionCreators(state, nil)

	local navigation = {
		actions = actions,
		router = router,
		state = state,
		dispatch = dispatch,
		getScreenProps = getScreenProps,
		_dangerouslyGetParent = function()
			return nil
		end,
		isFirstRouteInParent = function(): boolean
			return true
		end,
		_childrenNavigation = getChildrenNavigationCache(getCurrentNavigation()),
	}

	function navigation.getChildNavigation(p)
		return getChildNavigation(navigation, p, getCurrentNavigation)
	end

	function navigation.isFocused(childKey): boolean
		local currentState = getCurrentNavigation().state
		local routes = currentState.routes
		local index = currentState.index

		return childKey == nil or routes[index].key == childKey
	end

	function navigation.addListener(event, handler)
		if event ~= Events.Action then
			return { remove = function() end }
		end
		actionSubscribers[handler] = true
		return {
			remove = function()
				actionSubscribers[handler] = nil
			end,
		}
	end

	local actionCreators = Object.assign(getNavigationActionCreators(navigation.state), actions)

	for actionName, _ in actionCreators do
		navigation[actionName] = function(...)
			navigation.dispatch(actionCreators[actionName](...))
		end
	end

	return navigation
end