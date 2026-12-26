local Logger = require(script.Parent.Parent.Logger)

local function fn(p, now) -- 1 equivalent call inferred from this helper
	return (p.UnixTimestampMillis - now.UnixTimestampMillis) / 1000
end

local function SimpleTimer(p)
	local v
	local now
	local v2

	local thread
	local timeoutThreshold = p and p.timeoutThreshold or nil
	local onReachingThreshold = p and p.onReachingThreshold or nil

	local function fn2() -- 1 equivalent call inferred from this helper
		if v and now then
			return now - v
		end
		return -1
	end

	local function getTime()
		local now2

		if v and not now then
			now2 = os.clock()
		elseif v then
			Logger:warning("Timer has been already stopped")
		else
			Logger:warning("Timer has not been started yet")
		end

		return if v and now2 then now2 - v else -1
	end

	local function fn3() -- 2 equivalent calls inferred from this helper
		if thread then
			task.cancel(thread)
		end
	end

	local function clear()
		v = nil
		now = nil
		fn3() -- inferred equivalent call
	end

	local function fn4() -- 1 equivalent call inferred from this helper
		if not timeoutThreshold or not onReachingThreshold then
			return
		end

		local onReachingThreshold2 = onReachingThreshold

		thread = task.delay(timeoutThreshold, function()
			thread = nil
			onReachingThreshold2()
		end)
	end

	local function start(p)
		if v then
			Logger:warning("Timer has been already started")
		else
			v = os.clock()
			v2 = p or DateTime.now()
			if p then
				v = fn(v2, DateTime.now()) -- inferred equivalent call
			end
			fn4() -- inferred equivalent call
		end
	end

	local function stop()
		fn3() -- inferred equivalent call

		if v and not now then
			now = os.clock()
		elseif v then
			Logger:warning("Timer has been already stopped")
		else
			Logger:warning("Timer has not been started yet")
		end

		return fn2() -- inferred equivalent call
	end

	local function getStartTimestamp()
		if not v2 then
			Logger:warning("Timer has not been started yet")
			return nil
		end

		return v2
	end

	return {
		start = start,
		getStartTimestamp = getStartTimestamp,
		stop = stop,
		clear = clear,
		getTime = getTime,
	}
end

return SimpleTimer