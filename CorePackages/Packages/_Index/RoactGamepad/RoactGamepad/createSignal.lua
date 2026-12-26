-- 6 of 7 functions are the same as in Otter 0.1.4 (Roblox/otter, MIT) and take their names from there; others: subscribe

local function addToMap(map, addKey, addValue) -- 1 equivalent call inferred from this helper
	local new = {}

	for key, value in pairs(map) do
		new[key] = value
	end

	new[addKey] = addValue

	return new
end

local function removeFromMap(map, removeKey) -- 1 equivalent call inferred from this helper
	local new = {}

	for key, value in pairs(map) do
		if key ~= removeKey then
			new[key] = value
		end
	end

	return new
end

local function createSignal()
	local connections = {}

	local function subscribe(_, callback)
		assert(typeof(callback) == "function", "Can only subscribe to signals with a function.")

		local connection = {
			callback = callback,
			disconnected = false,
		}

		connections = addToMap(connections, callback, connection) -- inferred equivalent call

		local function disconnect()
			assert(not connection.disconnected, "Listeners can only be disconnected once.")

			connection.disconnected = true
			connections = removeFromMap(connections, callback) -- inferred equivalent call
		end

		return disconnect
	end

	local function fire(_self, ...)
		for callback, connection in pairs(connections) do
			if not connection.disconnected then
				callback(...)
			end
		end
	end

	return {
		subscribe = subscribe,
		fire = fire,
	}
end

return createSignal