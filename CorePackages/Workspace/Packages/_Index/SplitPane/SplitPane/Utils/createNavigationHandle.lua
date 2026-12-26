local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local Signals = require(parent.Signals)
local Navigation = require(parent.Navigation)

local OnScreenStore = require(script.Parent.Parent.Stores.OnScreenStore)
local routeIdentity = require(script.Parent.routeIdentity)

local getRouteKeyIsInNavigationState = Navigation.getRouteKeyIsInNavigationState

local function createNavigationHandle(signal, value, callback)
	local value2 = if type(value) == "string" then value else nil
	local signal2, fn = Signals.createSignal(value2)
	local value3 = if type(value) == "function" then value else nil

	local computed = Signals.createComputed(function(p)
		local result = signal2(p)
		local result2 = signal(p)
		return result ~= nil and result2 ~= nil and getRouteKeyIsInNavigationState(result, result2)
	end)

	local computed2 = Signals.createComputed(function(p): boolean
		local result = signal2(p)
		local result2 = signal(p)
		if result == nil or result2 == nil then
			return false
		end

		local routeOnScreen = OnScreenStore.getRouteOnScreen(p, result)
		if routeOnScreen ~= nil then
			return routeOnScreen.isOnScreen == true
		end
		return routeIdentity.findOnFocusedPath(result2, function(p)
			return p.key == result
		end) ~= nil
	end)

	local signal3, fn2 = Signals.createSignal(false)
	local computed3 = Signals.createComputed(function(p)
		return signal3(p) and not computed(p)
	end)

	local effects = {}
	local done = false
	local function destroy()
		if done then
			return
		end
		done = true
		for _, effect in effects do
			effect()
		end
		if callback ~= nil then
			callback()
		end
	end

	local navigationHandle = {
		key = value2,
		isOpen = function(p)
			return not done and computed(p)
		end,
		isFocused = function(p)
			return not done and computed2(p)
		end,
		onClosed = function(callback)
			if computed3(false) then
				callback()
				return function() end
			end
			if done then
				return function() end
			end
			local effect
			effect = Signals.createEffect(function(p)
				if computed3(p) then
					callback()
					task.defer(function()
						effect()
					end)
				end
			end)
			table.insert(effects, effect)
			return effect
		end,
		onFocusChanged = function(callback)
			if done then
				return function() end
			end
			local lastValue = computed2(false)
			local effect = Signals.createEffect(function(p)
				local result = computed2(p)
				if result ~= lastValue then
					lastValue = result
					callback(result)
				end
			end)
			table.insert(effects, effect)
			return effect
		end,
		destroy = destroy,
	}

	if value3 ~= nil then
		local effect
		effect = Signals.createEffect(function(p)
			if signal2(false) ~= nil then
				return
			end
			local result = routeIdentity.findOnFocusedPath(signal(p), value3)
			if result ~= nil then
				fn(result.key)
				navigationHandle.key = result.key
				task.defer(function()
					effect()
				end)
			end
		end)
		table.insert(effects, effect)
	end

	table.insert(
		effects,
		Signals.createEffect(function(p)
			if computed(p) then
				fn2(true)
			end
		end)
	)

	table.insert(
		effects,
		Signals.createEffect(function(p)
			if computed3(p) then
				task.defer(destroy)
			end
		end)
	)

	return navigationHandle
end

local function fromRoduxStore(object, value)
	local function read() -- 2 equivalent calls inferred from this helper
		local navigation = object:getState().Navigation
		return if navigation then navigation.roactNavigationState else nil
	end
	local signal, fn = Signals.createSignal(read()) -- inferred equivalent call

	local changedConnection = if object.changed ~= nil
		then object.changed:connect(function()
			fn(read()) -- inferred equivalent call
		end)
		else nil

	return createNavigationHandle(signal, value, function()
		if changedConnection ~= nil then
			changedConnection:disconnect()
		end
	end)
end

return {
	new = createNavigationHandle,
	fromRoduxStore = fromRoduxStore,
}