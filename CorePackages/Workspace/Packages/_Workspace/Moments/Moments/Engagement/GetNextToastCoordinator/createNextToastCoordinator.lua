local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local HttpClient = require(parent.HttpClient)
local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)
local MomentsTypes = require(parent.MomentsTypes)
local Signals = require(parent.Signals)

local FFlagMomentsEngagementToastAnalytics = require(Moments.Flags.FFlagMomentsEngagementToastAnalytics)

local list = { "comments", "reactionMilestone", "likes", "rollup" }

local signal = Signals.createSignal(false)

local function defaultSchedule(p: number, callback)
	local thread = task.delay(p / 1000, callback)
	return function()
		pcall(task.cancel, thread)
	end
end

local function observeRequest(p, callback)
	local done = false
	local effect

	local function stop() -- 1 equivalent call inferred from this helper
		if done then
			return
		end
		done = true
		if effect ~= nil then
			effect()
			effect = nil
		end
		p.dispose()
	end

	local function settle(state) -- 2 equivalent calls inferred from this helper
		if done or state.status == "pending" then
			return
		end
		stop() -- inferred equivalent call
		callback(state)
	end

	local state = p.state(false)
	if state.status ~= "pending" then
		settle(state) -- inferred equivalent call
		return stop
	end

	effect = Signals.createEffect(function(p2)
		settle(p.state(p2)) -- inferred equivalent call
	end)
	if done and effect ~= nil then
		effect()
		effect = nil
	end

	return stop
end

local function createNextToastCoordinator(data)
	local schedule = data.schedule or defaultSchedule

	local signal2, fn = Signals.createSignal(nil)
	local trigger

	local signal3, fn2 = Signals.createSignal({})
	local count = 0
	local signal4, fn3 = Signals.createSignal(true)

	local signal5, fn4 = Signals.createSignal({})
	local count2 = 0

	local computed = Signals.createComputed(function(p)
		local set = {}
		for _, keys in signal5(p) do
			for _, key in keys do
				set[key] = true
			end
		end
		local result = {}
		for _, item in list do
			if set[item] then
				table.insert(result, item)
			end
		end
		return result
	end)

	local computed2 = Signals.createComputed(function(p): boolean
		for _, fn in signal3(p) do
			if not fn(p) then
				return true
			end
		end
		return false
	end)

	local computed3 = Signals.createComputed(function(p)
		return computed2(p)
			and signal4(p)
			and signal2(p) == nil
			and not data.getHasOtherToast(p)
			and not data.getIsUploading(p)
			and not data.getIsCoveringSheetOpen(p)
			and #computed(p) > 0
	end)

	local v

	local currentStop
	local fn5

	local v2 = false
	local flag = false

	local function clearTimer() -- 3 equivalent calls inferred from this helper
		if fn5 ~= nil then
			fn5()
			fn5 = nil
		end
		v2 = false
	end

	local fn6

	local function enqueue(kind, fromPing: boolean) -- 4 equivalent calls inferred from this helper
		if flag then
			return
		end
		local v3 = v
		v = {
			trigger = (kind == "open" or v3 ~= nil and v3.trigger == "open") and "open" or "live",
			fromPing = fromPing or v3 ~= nil and v3.fromPing,
		}
		fn6()
	end

	local function retryLater(p: number, flag: boolean) -- 2 equivalent calls inferred from this helper
		clearTimer() -- inferred equivalent call
		v2 = flag
		fn5 = schedule(p, function()
			fn5 = nil
			v2 = false
			enqueue(nil) -- inferred equivalent call
		end)
	end

	local function settle(p, p2)
		if p2.status ~= "succeeded" or p2.result == nil then
			return
		end
		local result = p2.result
		if result.toast ~= nil then
			if FFlagMomentsEngagementToastAnalytics then
				trigger = p.trigger
			end
			fn(result.toast)
		elseif result.retryAfter ~= nil then
			local retryAfter = math.clamp(result.retryAfter, 1, 1800)
			retryLater(retryAfter * 1000, false) -- inferred equivalent call
		elseif p.fromPing then
			retryLater(2000, true) -- inferred equivalent call
		end
	end

	fn6 = function()
		local v3 = v
		if flag or currentStop ~= nil or v3 == nil or not computed3(false) then
			return
		end
		v = nil
		if v2 then
			v3 = { trigger = v3.trigger, fromPing = true }
		end
		clearTimer() -- inferred equivalent call

		local flag2 = false
		local stop = observeRequest(
			data.postNextToast({
				surface = "moments",
				kinds = computed(false),
				trigger = v3.trigger,
			}, data.network),
			function(p)
				flag2 = true
				currentStop = nil
				settle(v3, p)
				fn6()
			end
		)
		if not flag2 then
			currentStop = stop
		end
	end

	local currentHasKey = false
	local list2 = {
		Signals.createEffect(function(p)
			local hasKey = next(signal3(p)) ~= nil
			local result = computed3(p)

			local v = hasKey and not currentHasKey
			currentHasKey = hasKey

			if v then
				enqueue("open") -- inferred equivalent call
			elseif result then
				fn6()
			end
		end),
	}

	local function ping()
		enqueue(nil, true) -- inferred equivalent call
	end

	local function request(p) -- 2 equivalent calls inferred from this helper
		enqueue(p) -- inferred equivalent call
	end

	local function markSurfaceVisible(p)
		count += 1
		local key = count
		fn2(function(p2)
			local clone = table.clone(p2)
			clone[key] = p or signal
			return clone
		end)
		return function()
			fn2(function(dict)
				if dict[key] == nil then
					return dict
				end
				local clone = table.clone(dict)
				clone[key] = nil
				return clone
			end)
		end
	end

	local function setForegrounded(foregrounded: boolean) -- 2 equivalent calls inferred from this helper
		if foregrounded and not signal4(false) then
			request("open") -- inferred equivalent call
		end
		fn3(foregrounded)
	end

	local function registerKinds(p)
		count2 += 1
		local key = count2
		fn4(function(p2)
			local clone = table.clone(p2)
			clone[key] = table.clone(p)
			return clone
		end)
		return function()
			fn4(function(dict)
				if dict[key] == nil then
					return dict
				end
				local clone = table.clone(dict)
				clone[key] = nil
				return clone
			end)
		end
	end

	local connections = {}
	if data.onAppHidden ~= nil and data.onAppShown ~= nil then
		table.insert(
			connections,
			data.onAppHidden:Connect(function()
				setForegrounded(false) -- inferred equivalent call
			end)
		)

		table.insert(
			connections,
			data.onAppShown:Connect(function()
				setForegrounded(true) -- inferred equivalent call
			end)
		)
	end

	local function toastClosed()
		if signal2(false) == nil then
			return
		end
		request(nil) -- inferred equivalent call
		if FFlagMomentsEngagementToastAnalytics then
			trigger = nil
		end
		fn(nil)
	end

	local function dispose()
		flag = true
		v = nil
		clearTimer() -- inferred equivalent call
		if currentStop ~= nil then
			currentStop()
			currentStop = nil
		end
		for _, item in list2 do
			item()
		end
		table.clear(list2)
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
	end

	local function getCurrentToastTrigger()
		return trigger
	end

	return {
		getCurrentToast = signal2,
		getCurrentToastTrigger = getCurrentToastTrigger,
		ping = ping,
		request = request,
		markSurfaceVisible = markSurfaceVisible,
		setForegrounded = setForegrounded,
		registerKinds = registerKinds,
		toastClosed = toastClosed,
		dispose = dispose,
	}
end

return createNextToastCoordinator