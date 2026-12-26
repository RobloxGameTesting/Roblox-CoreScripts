local function defaultCompareFn(a, b): boolean
	return a.value < b.value
end

local function sortTableByValue(items, callback)
	local result = {}
	local comparator = callback or defaultCompareFn

	for key, item in items do
		table.insert(result, { key = key, value = item })
	end

	table.sort(result, comparator)

	return result
end

return sortTableByValue