-- 4 of 4 functions are the same as in Timers 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local Status = newproxy(false)

return function(delayImpl)
	local function setTimeout(callback, delayTime: number?, ...)
		local args = { ... }
		local task = { [Status] = 1 }

		if delayTime == nil then
			delayTime = 0
		end

		delayImpl(delayTime / 1000, function()
			if task[Status] == 1 then
				callback(unpack(args))
				task[Status] = 2
			end
		end)

		return task
	end

	local function clearTimeout(task)
		if task == nil then
			return
		end
		if task[Status] == 1 then
			task[Status] = 3
		end
	end

	return {
		setTimeout = setTimeout,
		clearTimeout = clearTimeout,
	}
end