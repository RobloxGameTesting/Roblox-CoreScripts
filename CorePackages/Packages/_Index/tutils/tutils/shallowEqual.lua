return function(items, items2, dict): boolean
	if not items or not items2 then
		return false
	elseif items == items2 then
		return true
	end
	if not dict then
		dict = {}
	end

	for k, item in pairs(items) do
		if items2[k] ~= item and not dict[k] then
			return false
		end
	end
	for k, item in pairs(items2) do
		if items[k] ~= item and not dict[k] then
			return false
		end
	end

	return true
end