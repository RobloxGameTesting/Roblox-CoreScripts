return function(items, dict)
	local result = {}
	for k, item in pairs(items) do
		if dict[k] then
			result[k] = item < dict[k] and dict[k] or item
		else
			error("tables did not have matching indices")
			return
		end
	end
	return result
end