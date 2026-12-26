-- 15 of 16 functions are the same as in Scheduler 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local exports = {}

local currentTime = 0
local scheduledCallback
local scheduledTimeout
local timeoutTime = -1
local yieldedValues
local expectedNumberOfYields = -1
local didStop = false
local isFlushing = false
local needsPaint = false
local shouldYieldForPaint = false
local Package = script.Parent.Parent.Parent
local console = require(Package.Shared).console
local ConsolePatchingDev = require(Package.Shared).ConsolePatchingDev
local disabledLog = ConsolePatchingDev.disabledLog

function exports.requestHostCallback(callback)
	scheduledCallback = callback
end

function exports.cancelHostCallback()
	scheduledCallback = nil
end

function exports.requestHostTimeout(callback, ms: number)
	scheduledTimeout = callback
	timeoutTime = currentTime + ms
end

function exports.cancelHostTimeout()
	scheduledTimeout = nil
	timeoutTime = -1
end

function exports.shouldYieldToHost(): boolean
	local values = yieldedValues

	if
		expectedNumberOfYields ~= -1 and values ~= nil and #values >= expectedNumberOfYields
		or shouldYieldForPaint and needsPaint
	then
		didStop = true
		return true
	end

	return false
end

function exports.getCurrentTime()
	return currentTime
end

function exports.forceFrameRate() end

function exports.reset()
	if isFlushing then
		error("Cannot reset while already flushing work.")
	end

	currentTime = 0
	scheduledCallback = nil
	scheduledTimeout = nil
	timeoutTime = -1
	yieldedValues = nil
	expectedNumberOfYields = -1
	didStop = false
	isFlushing = false
	needsPaint = false
end

function exports.unstable_flushNumberOfYields(count: number)
	if isFlushing then
		error("Already flushing work.")
	end

	if scheduledCallback ~= nil then
		local cb = scheduledCallback
		expectedNumberOfYields = count
		isFlushing = true

		local ok, result = pcall(function()
			local hasMoreWork
			repeat
				hasMoreWork = cb(true, currentTime)
			until not hasMoreWork or didStop

			if not hasMoreWork then
				scheduledCallback = nil
			end
		end)

		expectedNumberOfYields = -1
		didStop = false
		isFlushing = false

		if not ok then
			error(result)
		end
	end
end

function exports.unstable_flushUntilNextPaint()
	if isFlushing then
		error("Already flushing work.")
	end

	if scheduledCallback ~= nil then
		local cb = scheduledCallback
		shouldYieldForPaint = true
		needsPaint = false
		isFlushing = true

		local ok, result = pcall(function()
			local hasMoreWork
			repeat
				hasMoreWork = cb(true, currentTime)
			until not hasMoreWork or didStop

			if not hasMoreWork then
				scheduledCallback = nil
			end
		end)

		shouldYieldForPaint = false
		didStop = false
		isFlushing = false

		if not ok then
			error(result)
		end
	end
end

function exports.unstable_flushExpired()
	if isFlushing then
		error("Already flushing work.")
	end
	if scheduledCallback ~= nil then
		isFlushing = true
		local ok, result = pcall(function()
			local hasMoreWork = scheduledCallback(false, currentTime)
			if not hasMoreWork then
				scheduledCallback = nil
			end
		end)

		isFlushing = false

		if not ok then
			error(result)
		end
	end
end

function exports.unstable_flushAllWithoutAsserting(): boolean
	if isFlushing then
		error("Already flushing work.")
	end
	if scheduledCallback ~= nil then
		local cb = scheduledCallback
		isFlushing = true
		local ok, result = pcall(function()
			local hasMoreWork
			repeat
				hasMoreWork = cb(true, currentTime)
			until not hasMoreWork

			if not hasMoreWork then
				scheduledCallback = nil
			end
		end)

		isFlushing = false

		if not ok then
			error(result)
		end

		return true
	end
	return false
end

function exports.unstable_clearYields()
	if yieldedValues == nil then
		return {}
	end
	local values = yieldedValues
	yieldedValues = nil
	return values
end

function exports.unstable_flushAll()
	if yieldedValues ~= nil then
		error(
			"Log is not empty. Assert on the log of yielded values before flushing additional work."
		)
	end

	exports.unstable_flushAllWithoutAsserting()
	if yieldedValues ~= nil then
		error(
			"While flushing work, something yielded a value. Use an assertion helper to assert on the log of yielded values, e.g. expect(Scheduler).toFlushAndYield([...])"
		)
	end
end

function exports.unstable_yieldValue(value)
	if console.log == disabledLog then
		return
	end

	if yieldedValues == nil then
		yieldedValues = { value }
	else
		table.insert(yieldedValues, value)
	end
end

function exports.unstable_advanceTime(ms: number)
	if console.log == disabledLog then
		return
	end

	currentTime += ms

	if scheduledTimeout ~= nil and timeoutTime <= currentTime then
		scheduledTimeout(currentTime)
		timeoutTime = -1
		scheduledTimeout = nil
	end
end

function exports.requestPaint()
	needsPaint = true
end

return exports