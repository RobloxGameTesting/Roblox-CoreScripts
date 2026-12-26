local function throttle(callback, value: number?)
	local debounce = false
	local duration = value or 1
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

return throttle