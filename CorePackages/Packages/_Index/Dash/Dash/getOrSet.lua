-- 1 of 1 functions is the same as in Dash 3.3.1 (Roblox/dash, MIT) and takes its names from there

local function getOrSet(input, key, getValue)
	if input[key] == nil then
		input[key] = getValue(input, key)
	end
	return input[key]
end

return getOrSet