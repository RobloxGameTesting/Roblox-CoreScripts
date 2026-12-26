-- 4 of 4 functions are the same as in Timers 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local Status = newproxy(false)

return function(delayImpl)
	local function setInterval(callback, intervalTime: number, ...)
		local args = { ... }
		local task = { [Status] = 1 }

		if intervalTime == nil then
			intervalTime = 0
		end

		local intervalTimeMs = intervalTime / 1000

		local function delay_()
			delayImpl(intervalTimeMs, function()
				if task[Status] == 1 then
					callback(unpack(args))
					delay_()
				end
			end)
		end

		delay_()

		return task
	end

	local function clearInterval(task)
		if task == nil then
			return
		end

		if task[Status] == 1 then
			task[Status] = 3
		end
	end

	return {
		setInterval = setInterval,
		clearInterval = clearInterval,
	}
end