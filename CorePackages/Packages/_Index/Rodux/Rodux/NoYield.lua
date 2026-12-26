-- 2 of 2 functions are the same as in Rodux 3.3.2 (Roblox/rodux, Apache-2.0) and take their names from there

local function resultHandler(co, ok, ...)
	if not ok then
		error(debug.traceback(co, (...)), 2)
	end

	if coroutine.status(co) ~= "dead" then
		error(debug.traceback(co, "Attempted to yield inside changed event!"), 2)
	end

	return ...
end

local function NoYield(callback, ...)
	local co = coroutine.create(callback)

	return resultHandler(co, coroutine.resume(co, ...))
end

return NoYield