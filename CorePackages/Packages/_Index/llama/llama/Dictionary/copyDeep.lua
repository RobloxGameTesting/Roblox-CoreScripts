-- 1 of 1 functions is the same as in llama 1.0.0 (freddylist/llama, MIT) and takes its names from there

local function copyDeep(dictionary)
	local dictionaryType = type(dictionary)
	assert(dictionaryType == "table", "expected a table for first argument, got " .. dictionaryType)

	local new = {}

	for k, dictionary2 in pairs(dictionary) do
		if type(dictionary2) == "table" then
			new[k] = copyDeep(dictionary2)
		else
			new[k] = dictionary2
		end
	end

	return new
end

return copyDeep