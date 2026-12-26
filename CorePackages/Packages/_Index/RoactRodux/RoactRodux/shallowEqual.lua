-- 1 of 1 functions is the same as in RoactRodux 0.5.1 (Roblox/roact-rodux, Apache-2.0) and takes its names from there

local function shallowEqual(a, b): boolean
	if a == nil then
		return b == nil
	elseif b == nil then
		return a == nil
	end

	for key, value in pairs(a) do
		if value ~= b[key] then
			return false
		end
	end

	for key, value in pairs(b) do
		if value ~= a[key] then
			return false
		end
	end

	return true
end

return shallowEqual