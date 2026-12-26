-- 8 of 9 functions are the same as in Scheduler 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local TracingSubscriptions = {}
local Package = script.Parent.Parent
local Object = require(Package.LuauPolyfill).Object

local Tracing = require(script.Parent.Tracing)

local ReactFeatureFlags = require(Package.Shared).ReactFeatureFlags

local enableSchedulerTracing = ReactFeatureFlags.enableSchedulerTracing
local __subscriberRef = Tracing.__subscriberRef

local subscribers = {}
if enableSchedulerTracing then
	subscribers = {}
end

function TracingSubscriptions.unstable_subscribe(subscriber)
	if enableSchedulerTracing then
		subscribers[subscriber] = true

		if #Object.keys(subscribers) == 1 then
			__subscriberRef.current = {
				onInteractionScheduledWorkCompleted = onInteractionScheduledWorkCompleted,
				onInteractionTraced = onInteractionTraced,
				onWorkCanceled = onWorkCanceled,
				onWorkScheduled = onWorkScheduled,
				onWorkStarted = onWorkStarted,
				onWorkStopped = onWorkStopped,
			}
		end
	end
end

function TracingSubscriptions.unstable_unsubscribe(subscriber)
	if enableSchedulerTracing then
		subscribers[subscriber] = nil

		if #Object.keys(subscribers) == 0 then
			__subscriberRef.current = nil
		end
	end
end

function onInteractionTraced(interaction)
	local didCatchError = false
	local caughtError

	for subscriber, _ in subscribers do
		local ok, result = pcall(subscriber.onInteractionTraced, interaction)

		if not ok and not didCatchError then
			didCatchError = true
			caughtError = result
		end
	end

	if didCatchError then
		error(caughtError)
	end
end

function onInteractionScheduledWorkCompleted(interaction)
	local didCatchError = false
	local caughtError

	for subscriber, _ in subscribers do
		local ok, result = pcall(subscriber.onInteractionScheduledWorkCompleted, interaction)

		if not ok and not didCatchError then
			didCatchError = true
			caughtError = result
		end
	end

	if didCatchError then
		error(caughtError)
	end
end

function onWorkScheduled(interactions, threadID: number)
	local didCatchError = false
	local caughtError

	for subscriber, _ in subscribers do
		local ok, result = pcall(subscriber.onWorkScheduled, interactions, threadID)

		if not ok and not didCatchError then
			didCatchError = true
			caughtError = result
		end
	end

	if didCatchError then
		error(caughtError)
	end
end

function onWorkStarted(interactions, threadID: number)
	local didCatchError = false
	local caughtError

	for subscriber, _ in subscribers do
		local ok, result = pcall(subscriber.onWorkStarted, interactions, threadID)

		if not ok and not didCatchError then
			didCatchError = true
			caughtError = result
		end
	end

	if didCatchError then
		error(caughtError)
	end
end

function onWorkStopped(interactions, threadID: number)
	local didCatchError = false
	local caughtError

	for subscriber, _ in subscribers do
		local ok, result = pcall(subscriber.onWorkStopped, interactions, threadID)

		if not ok and not didCatchError then
			didCatchError = true
			caughtError = result
		end
	end

	if didCatchError then
		error(caughtError)
	end
end

function onWorkCanceled(interactions, threadID: number)
	local didCatchError = false
	local caughtError

	for subscriber, _ in subscribers do
		local ok, result = pcall(subscriber.onWorkCanceled, interactions, threadID)

		if not ok and not didCatchError then
			didCatchError = true
			caughtError = result
		end
	end

	if didCatchError then
		error(caughtError)
	end
end

return TracingSubscriptions