local function debounce(callback, duration: number?)
	local lastTime = 0
	return function(...)
		local args = { ... }
		local now = time()
		lastTime = now
		task.delay(duration, function()
			if lastTime == now then
				callback(unpack(args))
			end
		end)
	end
end

return debounce