local function getInvalidAssetIdsToAssetTypeIdMap(items, dict)
	local invalidAssetIdsToAssetTypeIdMap = {}
	for k, item in items do
		if not dict[k] then
			invalidAssetIdsToAssetTypeIdMap[k] = item
		end
	end
	return invalidAssetIdsToAssetTypeIdMap
end

return getInvalidAssetIdsToAssetTypeIdMap