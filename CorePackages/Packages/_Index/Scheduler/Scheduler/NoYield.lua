-- 2 of 2 functions are the same as in Scheduler 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local function resultHandler(co: thread, ok: boolean, ...)
	if not ok then
		local err = ...
		if typeof(err) == "string" then
			error(debug.traceback(co, err), 3)
		else
			error(err, 3)
		end
	end

	if coroutine.status(co) ~= "dead" then
		error(
			debug.traceback(
				co,
				"\nYielding is not allowed inside components or hooks.\n\nYielding in a component stalls React's scheduler, freezing the entire application until the yield completes.\nCheck the stack trace below to find the exact location of the yield.\n\nFor more details and how to fix this, see: go/react-yield-error\n"
			),
			3
		)
	end

	return ...
end

local function NoYield(callback, ...)
	local co = coroutine.create(callback)
	return resultHandler(co, coroutine.resume(co, ...))
end

return NoYield