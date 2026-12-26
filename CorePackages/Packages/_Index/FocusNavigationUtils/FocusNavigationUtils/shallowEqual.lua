-- 1 of 1 functions is the same as in FocusNavigationUtils 2.2.0 (Roblox/focus-navigation, MIT) and takes its names from there

local function shallowEqual(a, b): boolean
	for key, value in a do
		if b[key] ~= value then
			return false
		end
	end

	for key, value in b do
		if a[key] ~= value then
			return false
		end
	end

	return true
end

return shallowEqual