return function(callback, p: number)
	local thread
	local duration = p / 1000
	return {
		cancel = function()
			if thread then
				task.cancel(thread)
				thread = nil
			end
		end,
		call = function(...)
			local args = { ... }
			thread = task.delay(duration, function()
				callback(unpack(args))
			end)
		end,
	}
end