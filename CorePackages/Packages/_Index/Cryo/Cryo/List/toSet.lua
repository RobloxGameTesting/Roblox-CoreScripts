-- 1 of 1 functions is the same as in Cryo 1.1.0 (Roblox/cryo, MIT) and takes its names from there

local function toSet(list)
	local new = {}

	for i = 1, #list do
		new[list[i]] = true
	end

	return new
end

return toSet