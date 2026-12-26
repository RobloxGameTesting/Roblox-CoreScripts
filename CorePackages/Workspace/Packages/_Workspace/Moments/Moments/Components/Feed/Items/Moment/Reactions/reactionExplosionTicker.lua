local RunService = game:GetService("RunService")

local function createTicker(p)
	local stepSignal = if p ~= nil then p.stepSignal else nil
	local clock = (if p ~= nil then p.clock else nil) or os.clock

	local list = {}
	local connection

	local function step(dt: number?) -- 1 equivalent call inferred from this helper
		local v = dt or clock()

		for _, fn in table.clone(list) do
			fn(v)
		end
	end

	local function connectIfNeeded() -- 1 equivalent call inferred from this helper
		if connection ~= nil or #list == 0 then
			return
		end
		connection = (stepSignal or RunService.PreRender):Connect(function()
			step() -- inferred equivalent call
		end)
	end

	local function disconnectIfEmpty() -- 1 equivalent call inferred from this helper
		if connection ~= nil and #list == 0 then
			connection:Disconnect()
			connection = nil
		end
	end

	local function add(callback)
		table.insert(list, callback)
		connectIfNeeded() -- inferred equivalent call

		local done = false
		return function()
			if done then
				return
			end
			done = true
			local index = table.find(list, callback)
			if index ~= nil then
				table.remove(list, index)
			end
			disconnectIfEmpty() -- inferred equivalent call
		end
	end

	return {
		add = add,
		step = step,
		getActiveCount = function()
			return #list
		end,
		isConnected = function(): boolean
			return connection ~= nil
		end,
	}
end

return {
	createTicker = createTicker,
	shared = createTicker(),
}