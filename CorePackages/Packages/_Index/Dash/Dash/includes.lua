-- 1 of 1 functions is the same as in Dash 3.3.1 (Roblox/dash, MIT) and takes its names from there

local function includes(input, item): boolean
	if item == nil then
		return false
	end
	for _, child in input do
		if child == item then
			return true
		end
	end
	return false
end

return includes