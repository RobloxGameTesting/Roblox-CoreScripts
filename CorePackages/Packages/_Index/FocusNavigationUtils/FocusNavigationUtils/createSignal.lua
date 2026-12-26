-- 4 of 4 functions are the same as in Roact in FocusNavigationUtils 2.2.0 (Roblox/roact, Apache-2.0) and take their names from there

local function createSignal(initialValue)
	local subscriptions = {}
	local suspendedSubscriptions = {}

	local lastValue = initialValue
	local firing = false

	local function subscribe(_self, callback)
		local subscription = {
			callback = callback,
			unsubscribed = false,
		}

		if firing and not subscriptions[callback] then
			suspendedSubscriptions[callback] = subscription
		else
			subscriptions[callback] = subscription
		end

		local function unsubscribe(_self)
			subscription.unsubscribed = true
			subscriptions[callback] = nil
			suspendedSubscriptions[callback] = nil
		end

		return { unsubscribe = unsubscribe }
	end

	local function getValue(_)
		return lastValue
	end

	local function fire(value)
		lastValue = value
		firing = true
		for callback, subscription in subscriptions do
			if not subscription.unsubscribed and not suspendedSubscriptions[callback] then
				callback(value)
			end
		end

		firing = false
		for callback, subscription in suspendedSubscriptions do
			subscriptions[callback] = subscription
		end
		table.clear(suspendedSubscriptions)
	end

	return {
		subscribe = subscribe,
		getValue = getValue,
	}, fire
end

return createSignal