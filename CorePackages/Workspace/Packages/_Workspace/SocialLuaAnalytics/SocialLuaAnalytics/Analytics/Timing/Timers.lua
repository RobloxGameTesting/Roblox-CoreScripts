local HttpService = game:GetService("HttpService")
local SimpleTimer = require(script.Parent.SimpleTimer)
local Logger = require(script.Parent.Parent.Logger)

local function Timers(p)
	local simpleTimers = {}

	local function fn(key: string) -- 2 equivalent calls inferred from this helper
		if not simpleTimers[key] then
			Logger:warning("(Clear) Timer with this key doesn't exist: " .. tostring(key))
			return
		end

		simpleTimers[key].clear()
		simpleTimers[key] = nil
	end

	local function fn2(p: string, onReachingThreshold) -- 1 equivalent call inferred from this helper
		if onReachingThreshold then
			return function()
				fn(p) -- inferred equivalent call
				onReachingThreshold()
			end
		end
		return nil
	end

	local function fn3(p2: string?): string
		local v = p2 or HttpService:GenerateGUID(false)
		if simpleTimers[v] then
			Logger:warning("(Start) Timer with this key already exists: " .. tostring(v))
		else
			simpleTimers[v] = SimpleTimer({
				timeoutThreshold = p and p.timeoutThreshold or nil,
				onReachingThreshold = p and fn2(v, p.onReachingThreshold) or nil, -- inferred equivalent call
			})
		end

		return v
	end

	local function start(p: string?, p2)
		local result = fn3(p)
		simpleTimers[result].start(p2)

		return result
	end

	local function stop(key: string)
		if not simpleTimers[key] then
			Logger:warning("(Stop) Timer with this key doesn't exist: " .. tostring(key))
			return -1
		end

		local result = simpleTimers[key].stop()
		fn(key) -- inferred equivalent call

		return result
	end

	local function getTime(key: string)
		if not simpleTimers[key] then
			Logger:warning("(getTime) Timer with this key doesn't exist: " .. tostring(key))
			return -1
		end

		return simpleTimers[key].getTime()
	end

	local function getStartTimestamp(key: string)
		if not simpleTimers[key] then
			Logger:warning("(startTimeStamp) Timer with this key doesn't exist: " .. tostring(key))
			return nil
		end

		return simpleTimers[key].getStartTimestamp()
	end

	return {
		start = start,
		stop = stop,
		getTime = getTime,
		getStartTimestamp = getStartTimestamp,
	}
end

return Timers