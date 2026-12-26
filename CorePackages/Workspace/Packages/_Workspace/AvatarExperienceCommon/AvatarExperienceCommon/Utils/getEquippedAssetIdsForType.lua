local function getEquippedAssetIdsForType(dict, key: string)
	local keys = {}

	if not dict then
		return keys
	end

	local entry = dict[key]
	if entry then
		for key2, _ in entry do
			table.insert(keys, key2)
		end
	end

	return keys
end

return getEquippedAssetIdsForType