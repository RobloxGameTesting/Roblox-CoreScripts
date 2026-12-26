local function debounce(callback, value: number?)
	local thread
	local duration = value or 0.5

	return function(...)
		local args = { ... }

		if thread then
			task.cancel(thread)
		end

		thread = task.delay(duration, function()
			callback(unpack(args))
			thread = nil
		end)
	end
end

return debounce