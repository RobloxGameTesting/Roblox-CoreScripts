-- 1 of 1 functions is the same as in Dash 3.3.1 (Roblox/dash, MIT) and takes its names from there

local function isCallable(value)
	return type(value) == "function"
		or type(value) == "table" and getmetatable(value) and getmetatable(value).__call ~= nil
		or false
end

return isCallable