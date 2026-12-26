return function(duration, callback)
	local debounce = false
	return function(...)
		if debounce then
			return
		end
		debounce = true
		task.delay(duration, function()
			debounce = false
		end)
		return callback(...)
	end
end