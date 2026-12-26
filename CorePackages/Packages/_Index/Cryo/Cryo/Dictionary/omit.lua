-- 1 of 1 functions is the same as in Cryo 1.1.0 (Roblox/cryo, MIT) and takes its names from there

local function omit(dictionary, ...)
	local new = table.clone(dictionary)
	for _, key in { ... } do
		new[key] = nil
	end
	return new
end

return omit