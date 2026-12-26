-- 1 of 1 functions is the same as in Dash 3.3.1 (Roblox/dash, MIT) and takes its names from there

local insert = table.insert

local function keys(input)
	local result = {}
	for key, _ in input do
		insert(result, key)
	end
	return result
end

return keys