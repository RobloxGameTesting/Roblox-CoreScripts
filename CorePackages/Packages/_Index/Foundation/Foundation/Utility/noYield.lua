local function noYield(callback)
	local function fn(thread: thread, flag: boolean, ...)
		if not flag then
			return nil
		end

		if coroutine.status(thread) ~= "dead" then
			return nil
		end

		return ...
	end

	local thread = coroutine.create(callback)
	return fn(thread, coroutine.resume(thread))
end

return noYield