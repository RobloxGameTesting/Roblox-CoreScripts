-- 1 of 1 functions is the same as in Cryo 1.1.0 (Roblox/cryo, MIT) and takes its names from there

local function filter(list, callback)
	local new = {}
	local index = 1

	for i = 1, #list do
		local value = list[i]
		if callback(value, i) then
			new[index] = value
			index += 1
		end
	end

	return new
end

return filter