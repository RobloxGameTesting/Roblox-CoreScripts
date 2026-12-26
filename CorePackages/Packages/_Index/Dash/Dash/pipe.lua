-- 2 of 2 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there

local function pipe(callback, ...)
	local fnCount = select("#", ...)
	if fnCount == 0 then
		return callback
	end
	local fns = { ... }
	return function(...)
		local result = { callback(...) }
		for i = 1, fnCount do
			result = { fns[i](unpack(result)) }
		end
		return unpack(result)
	end
end

return pipe