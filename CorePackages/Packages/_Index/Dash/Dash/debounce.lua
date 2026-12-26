-- 5 of 5 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there

local Dash = script.Parent
local assign = require(Dash.assign)

local function debounce(func, wait: number, options)
	local defaultOptions = {
		leading = false,
		trailing = true,
	}

	local resolvedOptions = assign(defaultOptions, options)

	local callId = 0
	local scheduledThread
	local isLeadingCalled = false
	local function fn() end

	if resolvedOptions.trailing then
		fn = function(currentCallId: number, shouldCallLeading: boolean, ...)
			if callId == currentCallId then
				isLeadingCalled = false

				if not shouldCallLeading then
					func(...)
				end
			end
		end
	elseif resolvedOptions.leading then
		fn = function(currentCallId: number)
			if callId == currentCallId then
				isLeadingCalled = false
			end
		end
	end

	return function(...)
		callId += 1
		local currentCallId = callId
		local shouldCallLeading = resolvedOptions.leading and not isLeadingCalled

		if scheduledThread then
			task.cancel(scheduledThread)
			scheduledThread = nil
		end

		if shouldCallLeading then
			isLeadingCalled = true
			func(...)
		end

		scheduledThread = task.delay(wait, fn, currentCallId, shouldCallLeading, ...)
	end
end

return debounce