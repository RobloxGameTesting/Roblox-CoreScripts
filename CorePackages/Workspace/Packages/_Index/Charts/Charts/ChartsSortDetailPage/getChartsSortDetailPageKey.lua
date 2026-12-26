local function serializeFilterSelections(items): string?
	if items == nil then
		return nil
	end
	local keys = {}
	for key in items do
		table.insert(keys, key)
	end
	if #keys == 0 then
		return nil
	end
	table.sort(keys)
	local texts = {}
	for _, key in keys do
		table.insert(texts, `{key}={items[key]}`)
	end
	return table.concat(texts, "&")
end

local function getChartsSortDetailPageKey(kind: string?, kind2: string?, items): string
	local text
	if kind == nil or kind == "" then
		text = "ChartsSortDetail-Unknown"
	elseif kind2 and kind2 ~= "" then
		text = `ChartsSortDetail-{kind}-{kind2}`
	else
		text = `ChartsSortDetail-{kind}`
	end

	local serializedFilterSelections = serializeFilterSelections(items)
	if serializedFilterSelections then
		return `{text}?{serializedFilterSelections}`
	end
	return text
end

return getChartsSortDetailPageKey