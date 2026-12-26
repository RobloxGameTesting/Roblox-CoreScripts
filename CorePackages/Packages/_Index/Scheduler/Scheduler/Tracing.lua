-- 12 of 13 functions are the same as in Scheduler 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)

local Set = LuauPolyfill.Set
local Tracing = {}

local ReactFeatureFlags = require(Package.Shared).ReactFeatureFlags
local enableSchedulerTracing = ReactFeatureFlags.enableSchedulerTracing

local interactionIDCounter = 0
local count = 0

local interactionsRef

local subscriberRef

if enableSchedulerTracing then
	interactionsRef = { current = Set.new() }
	subscriberRef = { current = nil }
end

Tracing.__interactionsRef = interactionsRef
Tracing.__subscriberRef = subscriberRef

function Tracing.unstable_clear(callback)
	if not enableSchedulerTracing then
		return callback()
	end

	local prevInteractions = interactionsRef.current
	interactionsRef.current = Set.new()

	local ok, result = pcall(callback)

	interactionsRef.current = prevInteractions

	if not ok then
		error(result)
	end

	return result
end

function Tracing.unstable_getCurrent()
	if not enableSchedulerTracing then
		return nil
	end
	return interactionsRef.current
end

function Tracing.unstable_getThreadID()
	count += 1
	return count
end

function Tracing.unstable_trace(name: string, timestamp: number, callback, threadID_: number?)
	local threadID = if threadID_ ~= nil then threadID_ else 0

	if not enableSchedulerTracing then
		return callback()
	end

	local interaction = {
		__count = 1,
		id = interactionIDCounter,
		name = name,
		timestamp = timestamp,
	}
	interactionIDCounter += 1

	local prevInteractions = interactionsRef.current

	local interactions = Set.new(prevInteractions)
	interactions:add(interaction)
	interactionsRef.current = interactions

	local subscriber = subscriberRef.current
	local returnValue

	local ok, result = pcall(function()
		if subscriber ~= nil then
			subscriber.onInteractionTraced(interaction)
		end
	end)

	local ok2, result2 = pcall(function()
		if subscriber ~= nil then
			subscriber.onWorkStarted(interactions, threadID)
		end
	end)

	local ok3, result3 = pcall(function()
		returnValue = callback()
	end)

	interactionsRef.current = prevInteractions

	local ok4, result4 = pcall(function()
		if subscriber ~= nil then
			subscriber.onWorkStopped(interactions, threadID)
		end
	end)

	interaction.__count -= 1

	if subscriber ~= nil and interaction.__count == 0 then
		subscriber.onInteractionScheduledWorkCompleted(interaction)
	end

	if not ok4 then
		error(result4)
	end

	if not ok3 then
		error(result3)
	end

	if not ok2 then
		error(result2)
	end

	if not ok then
		error(result)
	end

	return returnValue
end

function Tracing.unstable_wrap(callback, threadID: number)
	if threadID == nil then
		threadID = 0
	end

	if not enableSchedulerTracing then
		return callback
	end

	local wrappedInteractions = interactionsRef.current

	local subscriber = subscriberRef.current
	if subscriber ~= nil then
		subscriber.onWorkScheduled(wrappedInteractions, threadID)
	end

	for _, interaction in wrappedInteractions do
		interaction.__count += 1
	end

	local hasRun = false

	local function _wrapped(self, ...)
		local prevInteractions = interactionsRef.current
		interactionsRef.current = wrappedInteractions

		subscriber = subscriberRef.current

		local ok, result = pcall(function(...)
			local returnValue

			local ok2, result2 = pcall(function()
				if subscriber ~= nil then
					subscriber.onWorkStarted(wrappedInteractions, threadID)
				end
			end)

			local ok3, result3 = pcall(function(...)
				returnValue = callback(...)
			end, ...)

			interactionsRef.current = prevInteractions

			if subscriber ~= nil then
				subscriber.onWorkStopped(wrappedInteractions, threadID)
			end

			if not ok3 then
				error(result3)
			end

			if not ok2 then
				error(result2)
			end

			return returnValue
		end, ...)

		if not hasRun then
			hasRun = true

			for _, interaction in wrappedInteractions do
				interaction.__count -= 1

				if subscriber ~= nil and interaction.__count == 0 then
					subscriber.onInteractionScheduledWorkCompleted(interaction)
				end
			end
		end

		if not ok then
			error(result)
		end

		return result
	end

	local function _cancel()
		subscriber = subscriberRef.current

		local ok, result = pcall(function()
			if subscriber ~= nil then
				subscriber.onWorkCanceled(wrappedInteractions, threadID)
			end
		end)

		for _, interaction in wrappedInteractions do
			interaction.__count -= 1

			if subscriber ~= nil and interaction.__count == 0 then
				subscriber.onInteractionScheduledWorkCompleted(interaction)
			end
		end

		if not ok then
			error(result)
		end
	end

	local wrapped = {}
	setmetatable(wrapped, { __call = _wrapped })
	wrapped.cancel = _cancel

	return wrapped
end

return Tracing