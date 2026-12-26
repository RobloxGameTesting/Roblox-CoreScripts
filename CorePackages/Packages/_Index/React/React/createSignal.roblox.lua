-- 10 of 10 functions are the same as in Roact in React 17.3.14 (Roblox/roact, Apache-2.0) and take their names from there

local function createSignal()
	local connections = {}
	local suspendedConnections = {}
	local firing = false

	return function(callback)
		assert(typeof(callback) == "function", "Can only subscribe to signals with a function.")

		local connection = {
			callback = callback,
			disconnected = false,
		}

		if firing and not connections[callback] then
			suspendedConnections[callback] = connection
		end

		connections[callback] = connection

		local function disconnect()
			assert(not connection.disconnected, "Listeners can only be disconnected once.")

			connection.disconnected = true
			connections[callback] = nil
			suspendedConnections[callback] = nil
		end

		return disconnect
	end, function(...)
		firing = true
		for callback, connection in connections do
			if not connection.disconnected and not suspendedConnections[callback] then
				callback(...)
			end
		end

		firing = false

		table.clear(suspendedConnections)
	end
end

local function fireConnections(connections, ...)
	for callback, connection in connections do
		if not connection.disconnected then
			callback(...)
		end
	end
	return nil
end

local function createReentrantSafeSignal()
	local connections = {}
	local pending = {}
	local depth = 0

	return function(callback)
		assert(typeof(callback) == "function", "Can only subscribe to signals with a function.")

		local connection = {
			callback = callback,
			disconnected = false,
		}

		if depth > 0 and connections[callback] == nil then
			pending[callback] = connection
		else
			connections[callback] = connection
		end

		local function disconnect()
			assert(not connection.disconnected, "Listeners can only be disconnected once.")

			connection.disconnected = true
			if connections[callback] == connection then
				connections[callback] = nil
			end
			if pending[callback] == connection then
				pending[callback] = nil
			end
		end

		return disconnect
	end, function(...)
		depth += 1

		local ok, err = pcall(fireConnections, connections, ...)
		depth -= 1

		if depth == 0 and next(pending) ~= nil then
			for callback, connection in pending do
				connections[callback] = connection
			end
			table.clear(pending)
		end

		if not ok then
			error(err, 0)
		end
	end
end

if require(script.Parent.Parent.Shared).ReactFeatureFlags.enableReentrantSafeSignals then
	return createReentrantSafeSignal
end
return createSignal