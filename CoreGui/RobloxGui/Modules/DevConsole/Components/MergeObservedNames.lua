local function mergeObservedNames(items, dict, key: string)
	local flag = false
	for _, item in items do
		local key2 = item[key]
		if key2 and not dict[key2] then
			dict[key2] = true
			flag = true
		end
	end
	return flag
end

return mergeObservedNames