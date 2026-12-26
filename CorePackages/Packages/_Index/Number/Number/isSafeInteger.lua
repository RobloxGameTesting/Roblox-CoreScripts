-- 2 of 2 functions are the same as in Number 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local isInteger = require(script.Parent.isInteger)
local MAX_SAFE_INTEGER = require(script.Parent.MAX_SAFE_INTEGER)

return function(value)
	return isInteger(value) and math.abs(value) <= MAX_SAFE_INTEGER
end