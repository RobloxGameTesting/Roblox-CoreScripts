local function formatTitle(list): string
	local displayNames = table.create(#list)
	for k, item in list do
		displayNames[k] = item.displayName
	end
	return table.concat(displayNames, ", ")
end

local function formatDescription(items): string
	local texts = {}
	for _, item in items do
		if item.username ~= nil and item.username ~= "" then
			table.insert(texts, `@{item.username}`)
		end
	end
	return table.concat(texts, ", ")
end

return {
	formatDescription = formatDescription,
	formatTitle = formatTitle,
}