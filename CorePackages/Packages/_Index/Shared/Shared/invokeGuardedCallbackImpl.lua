-- 1 of 2 functions is the same as in Shared 17.3.14 (Roblox/react-luau, MIT) and takes its names from there; others: the main chunk

local parent = script.Parent.Parent
local ReactGlobals = require(parent.ReactGlobals)

local describeError = require(script.Parent["ErrorHandling.roblox"]).describeError

local function invokeGuardedCallbackProd(reporter, name, func, context, ...)
	local ok
	local result
	if ReactGlobals.__YOLO__ then
		ok = true
		if context == nil then
			func(...)
		else
			func(context, ...)
		end
	elseif context == nil then
		ok, result = xpcall(func, describeError, ...)
	else
		ok, result = xpcall(func, describeError, context, ...)
	end

	if not ok then
		reporter.onError(result)
	end
end

if ReactGlobals.__DEV__ then
end

return invokeGuardedCallbackProd