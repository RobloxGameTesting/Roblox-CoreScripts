local function normalizeValue(value)
	if typeof(value) == "EnumItem" then
		return value.Name
	end

	if typeof(value) == "table" then
		local result = {}
		for k, value2 in value do
			result[k] = normalizeValue(value2)
		end
		return result
	end

	return value
end

return normalizeValue