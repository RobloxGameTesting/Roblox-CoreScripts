local function getAdjacentTabName(list, name: string, p: number)
	if #list < 2 then
		return nil
	end

	local clone = table.clone(list)
	table.sort(clone, function(a, b)
		return a.tabIndex < b.tabIndex
	end)

	local foundKey
	for k, v in clone do
		if v.name == name then
			foundKey = k
			break
		end
	end
	if foundKey == nil then
		return nil
	end

	local len = #clone

	local index = (foundKey - 1 + p) % len + 1
	return clone[index].name
end

return getAdjacentTabName