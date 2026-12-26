-- 1 of 1 functions is the same as in Shared 17.3.14 (Roblox/react-luau, MIT) and takes its names from there

local function is(x, y): boolean
	return x == y and (x ~= 0 or 1 / x == 1 / y) or x ~= x and y ~= y
end

return is