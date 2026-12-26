-- 1 of 1 functions is the same as in llama 1.0.0 (freddylist/llama, MIT) and takes its names from there

local function values(dictionary)
	local dictionaryType = type(dictionary)
	assert(dictionaryType == "table", "expected a table for first argument, got " .. dictionaryType)

	local valuesList = {}

	local index = 1

	for _, v in pairs(dictionary) do
		valuesList[index] = v
		index += 1
	end

	return valuesList
end

return values