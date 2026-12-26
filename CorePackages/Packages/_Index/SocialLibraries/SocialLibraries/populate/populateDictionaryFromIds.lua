local function populateDictionaryFromIds(items, dict)
	local result = {}

	for k, item in pairs(items) do
		if type(item) == "table" then
			result[k] = populateDictionaryFromIds(item, dict)
		else
			result[k] = dict[item]
		end
	end

	return result
end

return populateDictionaryFromIds