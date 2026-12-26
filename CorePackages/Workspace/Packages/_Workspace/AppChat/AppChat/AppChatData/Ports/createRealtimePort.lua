local function createRealtimePort(callback)
	local v

	local function getReceiver() -- 1 equivalent call inferred from this helper
		local v2 = v
		if v2 ~= nil then
			return v2
		end
		local result = callback()
		v = result
		return result
	end

	local function observe(p: string, callback)
		local result = getReceiver():observeEvent(p, callback) -- inferred equivalent call
		return function()
			result:disconnect()
		end
	end

	return { observe = observe }
end

return createRealtimePort