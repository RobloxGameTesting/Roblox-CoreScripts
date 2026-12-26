local reportMomentsRealtimeEvent = require(script.Parent.reportMomentsRealtimeEvent)

local functions = {
	schedule = function(duration: number, callback): thread
		return task.delay(duration, callback)
	end,
	cancel = function(thread: thread)
		task.cancel(thread)
	end,
}

local function createMomentsSessionHeartbeat(value: number?, callback, p)
	local v = value or 60

	local fn = callback or reportMomentsRealtimeEvent.reportMomentsSessionHeartbeat
	local v2 = p or functions
	local result
	local v3

	local function tick()
		if v3 == nil then
			return
		end
		fn(v3)
		result = v2.schedule(v, tick)
	end

	local function stop() -- 1 equivalent call inferred from this helper
		if result ~= nil then
			v2.cancel(result)
			result = nil
		end
		v3 = nil
	end

	local function start(p: string)
		stop() -- inferred equivalent call

		v3 = p
		result = v2.schedule(v, tick)
	end

	return {
		start = start,
		stop = stop,
	}
end

return createMomentsSessionHeartbeat