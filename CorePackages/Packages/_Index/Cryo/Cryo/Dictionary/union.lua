-- 1 of 1 functions is the same as in Cryo 1.1.0 (Roblox/cryo, MIT) and takes its names from there

local function union(dictionary1, dictionary2)
	local new = table.clone(dictionary1)

	for key, value in dictionary2 do
		new[key] = value
	end

	return new
end

return union