return function(callback, seconds)
	local lastTime = 0
	return function(...)
		local args = { ... }
		local now = time()
		lastTime = now
		delay(seconds, function()
			if lastTime == now then
				callback(unpack(args))
			end
		end)
	end
end