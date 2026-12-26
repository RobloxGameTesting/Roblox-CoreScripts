-- 1 of 1 functions is the same as in Dash 3.3.1 (Roblox/dash, MIT) and takes its names from there

local function reduce(input, handler, initial)
	local result = initial
	for key, value in input do
		result = handler(result, value, key)
	end
	return result
end

return reduce