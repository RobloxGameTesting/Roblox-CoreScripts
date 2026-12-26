local Package = script.Parent.Parent
local RoactNavigation = require(Package.RoactNavigation)
local getNavigation = RoactNavigation.getNavigation
local Actions = RoactNavigation.Actions
local Events = RoactNavigation.Events
local Signals = require(Package.Signals)
local createSignal = Signals.createSignal
local createComputed = Signals.createComputed

local SignalsExperimental = require(Package.SignalsExperimental)

local SharedFlags = require(Package.SharedFlags)
local FFlagSignalsNavP2NavigationPrimitives = SharedFlags.FFlagSignalsNavP2NavigationPrimitives

local __DEV__ = _G.__DEV__ or _G.__TESTEZ_RUNNING_TEST__

local types = require(script.Parent.types)

local function makeEvent(action, state, lastState) -- 2 equivalent calls inferred from this helper
	return table.freeze({
		type = Events.Action,
		action = action,
		state = state,
		lastState = lastState,
	})
end

local function createSignalsNavigationObject(p)
	local v = {}
	local events = {}
	local signal, fn = createSignal(false)

	local function notifySubscribers(event) -- 2 equivalent calls inferred from this helper
		for callback in v do
			task.spawn(callback, event)
		end
	end

	local function notifyEvents()
		if FFlagSignalsNavP2NavigationPrimitives then
			fn(false)
		end
		local previousEvents = events
		events = {}
		for _, previousEvent in previousEvents do
			notifySubscribers(previousEvent) -- inferred equivalent call
		end
	end

	local signal2, fn2 = createSignal(function()
		local action = Actions.init()
		local state = p.getStateForAction(action)
		local event = makeEvent(action, state) -- inferred equivalent call
		table.insert(events, event)
		return state
	end)

	local function dispatch(action): boolean
		if __DEV__ and action.type == "RESET_NAVIGATION_FOR_TESTING_ONLY__DO_NOT_USE_IN_PRODUCTION" then
			if FFlagSignalsNavP2NavigationPrimitives then
				fn(false)
			end
			fn2((p.getStateForAction(Actions.init())))
			return true
		end

		local lastState = signal2(false)
		local state = p.getStateForAction(action, lastState)
		local state2 = state or lastState
		local event = makeEvent(action, state2, lastState) -- inferred equivalent call
		if state == nil or state2 == lastState then
			notifySubscribers(event) -- inferred equivalent call
			return state == nil
		end

		table.insert(events, event)
		if FFlagSignalsNavP2NavigationPrimitives then
			SignalsExperimental.batch(function()
				fn(true)
				fn2(state2)
			end)
		else
			fn2(state2)
		end
		return true
	end

	local function fn3()
		return nil
	end

	local computed = createComputed(function(p2)
		local result = signal2(p2)
		return getNavigation(p, result, dispatch, v, function(_, p)
			return p
		end, function()
			return fn3()
		end)
	end)

	fn3 = computed

	return {
		dispatch = dispatch,
		notifyEvents = notifyEvents,
		getState = signal2,
		getNavigation = computed,
		getIsNavigating = signal,
	}
end

return createSignalsNavigationObject