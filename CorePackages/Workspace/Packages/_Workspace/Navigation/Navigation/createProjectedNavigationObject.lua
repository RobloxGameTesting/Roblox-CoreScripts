local Package = script.Parent.Parent
local RoactNavigation = require(Package.RoactNavigation)
local getNavigation = RoactNavigation.getNavigation
local Actions = RoactNavigation.Actions
local Signals = require(Package.Signals)
local createSignal = Signals.createSignal
local createComputed = Signals.createComputed
local SignalsExperimental = require(Package.SignalsExperimental)

local types = require(script.Parent.types)
local SharedFlags = require(Package.SharedFlags)
local FFlagSignalsNavPendingLock = SharedFlags.FFlagSignalsNavPendingLock

local __DEV__ = _G.__DEV__ or _G.__TESTEZ_RUNNING_TEST__

local duration = SharedFlags.FIntSignalsNavPendingLockFailsafeMs / 1000

local function createProjectedNavigationObject(p, p2)
	local onPendingFailsafeRelease = if p2 ~= nil then p2.onPendingFailsafeRelease else nil

	local v = {}
	local signal, fn = createSignal(false)

	local signal2, fn2 = createSignal(function()
		return (p.getStateForAction(Actions.init()))
	end)

	local fn3
	local list = {}

	local signal3, fn4 = createSignal(false)

	local dict = {}

	local function clearPending(key) -- 4 equivalent calls inferred from this helper
		if key == nil then
			table.clear(dict)
		elseif dict[key] ~= nil then
			dict[key] = nil
		else
			return
		end
		fn4(next(dict) ~= nil)
	end

	local function markPending(key)
		local v = { committed = false, pendingSince = os.clock() }
		dict[key] = v
		fn4(true)
		task.delay(duration, function()
			if dict[key] == v then
				clearPending(key) -- inferred equivalent call
				if onPendingFailsafeRelease ~= nil then
					onPendingFailsafeRelease(key, v.committed, v.pendingSince)
				end
			end
		end)
	end

	local function markPendingCommitted(key)
		local entry = dict[key]
		if entry ~= nil then
			entry.committed = true
		end
	end

	local function setDispatch(callback)
		fn3 = callback
		if #list > 0 then
			local v = list
			list = {}
			for _, v2 in v do
				callback(v2)
			end
		end
	end

	local function clearDispatch()
		fn3 = nil
		if FFlagSignalsNavPendingLock then
			clearPending(nil) -- inferred equivalent call
		end
	end

	local function update(p)
		if p == nil then
			return
		end
		SignalsExperimental.batch(function()
			fn2(p)
			fn(p.isTransitioning == true)
		end)
	end

	local function dispatch(p3): boolean
		if __DEV__ and p3.type == "RESET_NAVIGATION_FOR_TESTING_ONLY__DO_NOT_USE_IN_PRODUCTION" then
			SignalsExperimental.batch(function()
				fn2((p.getStateForAction(Actions.init())))
				fn(false)
				if FFlagSignalsNavPendingLock then
					clearPending(nil) -- inferred equivalent call
				end
			end)
			return true
		end

		if fn3 == nil then
			local result = signal2(false)
			local state = p.getStateForAction(p3, result)
			if state ~= nil and state ~= result then
				fn2(state)
			end
			table.insert(list, p3)
			return true
		end

		if FFlagSignalsNavPendingLock then
			markPending(p3)

			local flag = false
			task.defer(function()
				if not flag then
					clearPending(p3) -- inferred equivalent call
				end
			end)
			fn3(p3)
			flag = true
			return true
		end
		fn3(p3)
		return true
	end

	local function notifyEvents() end

	local function fn5()
		return nil
	end
	local computed = createComputed(function(p3)
		local result = signal2(p3)
		return getNavigation(p, result, dispatch, v, function(_, p)
			return p
		end, function()
			return fn5()
		end)
	end)
	fn5 = computed

	return {
		dispatch = dispatch,
		notifyEvents = notifyEvents,
		getState = signal2,
		getNavigation = computed,
		getIsNavigating = signal,
		getIsPending = signal3,
		update = update,
		setDispatch = setDispatch,
		clearDispatch = clearDispatch,
		clearPending = clearPending,
		markPendingCommitted = markPendingCommitted,
	}
end

return createProjectedNavigationObject