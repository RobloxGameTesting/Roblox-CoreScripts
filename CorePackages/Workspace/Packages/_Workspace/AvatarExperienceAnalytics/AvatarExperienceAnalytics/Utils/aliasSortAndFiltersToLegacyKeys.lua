local keys = {
	sort = "sortEnumValue",
	filterSalesType = "filterSalesTypeEnumValue",
	filterCreators = "filterCreatorsTypeEnumValue",
	filterPrice = "filterPriceEnumValue",
	filterUnavailableItems = "filterUnavailableItemsEnumValue",
}

local function aliasSortAndFiltersToLegacyKeys(dict)
	if type(dict) ~= "table" then
		return dict
	end

	local clone = table.clone(dict)
	for k, key in keys do
		local entry = dict[k]
		if entry ~= nil then
			clone[key] = entry
		end
	end

	return clone
end

return aliasSortAndFiltersToLegacyKeys