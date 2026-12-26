local function populateListFromIds(list, dict)
	local result = {}

	for _, item in ipairs(list) do
		if type(item) == "table" then
			table.insert(result, populateListFromIds(item, dict))
		else
			table.insert(result, dict[item])
		end
	end

	return result
end

return populateListFromIds