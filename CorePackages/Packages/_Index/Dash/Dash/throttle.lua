-- 5 of 5 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there

local Dash = script.Parent
local assign = require(Dash.assign)

local function throttle(func, wait: number, options)
	local defaultOptions = {
		leading = true,
		trailing = true,
	}

	local resolvedOptions = assign(defaultOptions, options)

	local delay = math.max(0, wait)
	local leading = resolvedOptions.leading
	local trailing = resolvedOptions.trailing

	local lastExecutionTime = -math.huge
	local scheduledThread
	local lastArgs = {}

	local function clearScheduled() -- 1 equivalent call inferred from this helper
		if scheduledThread then
			task.cancel(scheduledThread)
			scheduledThread = nil
		end
	end

	local function invoke() -- 1 equivalent call inferred from this helper
		lastExecutionTime = os.clock()
		scheduledThread = nil
		func(table.unpack(lastArgs))
	end

	return function(...)
		local now = os.clock()
		lastArgs = { ... }

		local timeSinceExecution = now - lastExecutionTime

		if leading and timeSinceExecution >= delay then
			clearScheduled() -- inferred equivalent call
			invoke() -- inferred equivalent call
			return
		end

		if trailing and not scheduledThread then
			local remaining = delay - (now - (lastExecutionTime == -math.huge and now or lastExecutionTime))
			if remaining < 0 then
				remaining = 0
			end
			scheduledThread = task.delay(remaining, invoke)
		end
	end
end

return throttle