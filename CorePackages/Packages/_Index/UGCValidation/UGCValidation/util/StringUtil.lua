local StringUtil = {}

function StringUtil.keysToString(items, separator: string, flag: boolean?): string
	local texts = {}
	for k in items do
		table.insert(texts, tostring(k))
	end

	if flag then
		table.sort(texts)
	end
	return table.concat(texts, separator)
end

return StringUtil