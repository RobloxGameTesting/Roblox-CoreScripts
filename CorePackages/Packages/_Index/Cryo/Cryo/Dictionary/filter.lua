-- 1 of 1 functions is the same as in Cryo 1.1.0 (Roblox/cryo, MIT) and takes its names from there

local function filter(dictionary, predicate)
	local new = {}

	for k, v in dictionary do
		if predicate(v, k) then
			new[k] = v
		end
	end

	return new
end

return filter