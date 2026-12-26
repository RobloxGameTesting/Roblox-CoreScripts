return function(callback, duration)
	local debounce = false

	return function(...)
		if debounce then
			return
		end
		debounce = true
		callback(...)
		task.delay(duration, function()
			debounce = false
		end)
	end
end