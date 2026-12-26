-- 5 of 5 functions are the same as in Signal 1.0.0 (Roblox/signal-lua, MIT) and take their names from there

local types = require(script.Parent.types)

local function createSignal()
	local subscriptions = {}
	local suspendedSubscriptions = {}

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

	local function fire(value)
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

	return { subscribe = subscribe }, fire
end

return createSignal