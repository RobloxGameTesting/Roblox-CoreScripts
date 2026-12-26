local function handleNoYieldValidation(thread: thread, flag: boolean, ...)
	if not flag then
		local message = ...
		if typeof(message) == "string" then
			error(debug.traceback(thread, message), 2)
		else
			error(tostring(message), 2)
		end
	end

	if coroutine.status(thread) ~= "dead" then
		error(debug.traceback(thread, "Attempted to yield!"), 2)
	end

	return ...
end

local function callWithValidation(callback, ...)
	local thread = coroutine.create(callback)
	return handleNoYieldValidation(thread, coroutine.resume(thread, ...))
end

local function callWithoutValidation(callback, ...)
	return callback(...)
end

return if _G.__SIGNALS_VALIDATION_ENABLED__ or _G.__DEV__ then callWithValidation else callWithoutValidation