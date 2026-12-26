-- 1 of 1 functions is the same as in Cryo 1.1.0 (Roblox/cryo, MIT) and takes its names from there

local function foldLeft(list, callback, initialValue)
	local accum = initialValue

	for i = 1, #list do
		accum = callback(accum, list[i], i)
	end

	return accum
end

return foldLeft