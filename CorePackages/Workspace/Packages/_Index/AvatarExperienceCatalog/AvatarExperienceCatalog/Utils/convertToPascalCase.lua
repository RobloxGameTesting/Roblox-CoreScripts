local function toPascalCase(text) -- 1 equivalent call inferred from this helper
	if type(text) ~= "string" then
		return tostring(text)
	end
	return text:gsub("^%l", string.upper)
end

local function convertToPascalCase(items)
	local result = {}
	for k, item in items do
		if type(k) ~= "string" then
			result[k] = item
		else
			local pascalCase = toPascalCase(k) -- inferred equivalent call
			if type(item) == "table" then
				result[pascalCase] = convertToPascalCase(item)
			else
				result[pascalCase] = item
			end
		end
	end

	return result
end

return convertToPascalCase