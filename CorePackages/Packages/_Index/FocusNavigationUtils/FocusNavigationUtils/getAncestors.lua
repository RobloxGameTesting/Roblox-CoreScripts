-- 1 of 1 functions is the same as in FocusNavigationUtils 2.2.0 (Roblox/focus-navigation, MIT) and takes its names from there

local function getAncestors(instance)
	local ancestorList = { instance }
	local current = instance
	while current.Parent do
		table.insert(ancestorList, current.Parent)
		current = current.Parent
	end
	return ancestorList
end

return getAncestors