-- 14 of 14 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local root = script.Parent
local Packages = root.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object

local StateUtils = {}

function StateUtils.get(state, key)
	for _, route in state.routes do
		if route.key == key then
			return route
		end
	end

	return nil
end

function StateUtils.indexOf(state, key)
	for index, route in state.routes do
		if route.key == key then
			return index
		end
	end

	return nil
end

function StateUtils.has(state, key): boolean
	for _, route in state.routes do
		if route.key == key then
			return true
		end
	end

	return false
end

function StateUtils.push(state, route)
	assert(
		StateUtils.indexOf(state, route.key) == nil,
		("should not push route with duplicated key %s"):format(route.key)
	)

	local routes = Array.concat(state.routes, { route })
	return Object.assign(table.clone(state), {
		index = #routes,
		routes = routes,
	})
end

function StateUtils.pop(state)
	if state.index <= 1 then
		return state
	end

	local routes = table.clone(state.routes)
	table.remove(routes, #routes)
	return Object.assign(table.clone(state), {
		index = #routes,
		routes = routes,
	})
end

function StateUtils.jumpToIndex(state, index)
	if index == state.index then
		return state
	end

	assert(state.routes[index] ~= nil, ("invalid index %d to jump to"):format(index))

	return Object.assign(table.clone(state), { index = index })
end

function StateUtils.jumpTo(state, key)
	local index = StateUtils.indexOf(state, key)
	assert(index ~= nil, ('attempt to jump to unknown key "%s"'):format(key))

	return StateUtils.jumpToIndex(state, index)
end

function StateUtils.back(state)
	local index = state.index - 1
	if not state.routes[index] then
		return state
	end

	return StateUtils.jumpToIndex(state, index)
end

function StateUtils.forward(state)
	local index = state.index + 1
	if not state.routes[index] then
		return state
	end

	return StateUtils.jumpToIndex(state, index)
end

function StateUtils.replaceAndPrune(state, key, route)
	local index = StateUtils.indexOf(state, key)
	local replaced = StateUtils.replaceAtIndex(state, index, route)

	return Object.assign(table.clone(replaced), {
		routes = { unpack(replaced.routes, 1, index) },
	})
end

function StateUtils.replaceAt(state, key, route, preserveIndex)
	local index = StateUtils.indexOf(state, key)
	local nextIndex = if preserveIndex then state.index else index
	local nextState = StateUtils.replaceAtIndex(state, index, route)
	nextState.index = nextIndex
	return nextState
end

function StateUtils.replaceAtIndex(state, index, route)
	assert(state.routes[index] ~= nil, ("invalid index %d for replacing route %s"):format(index, route.key))

	if state.routes[index] == route and index == state.index then
		return state
	end

	local routes = table.clone(state.routes)
	routes[index] = route

	return Object.assign(table.clone(state), {
		index = index,
		routes = routes,
	})
end

function StateUtils.reset(state, routes, index)
	assert(type(routes) == "table" and #routes > 0, "invalid routes to replace")

	local nextIndex = index or #routes

	if #state.routes == #routes and state.index == nextIndex then
		local routesAreEqual = true
		for i = 1, #routes do
			if state.routes[i] ~= routes[i] then
				routesAreEqual = false
				break
			end
		end

		if routesAreEqual then
			return state
		end
	end

	assert(routes[nextIndex] ~= nil, ("invalid index %d to reset"):format(nextIndex))

	return Object.assign(table.clone(state), {
		index = nextIndex,
		routes = routes,
	})
end

return StateUtils