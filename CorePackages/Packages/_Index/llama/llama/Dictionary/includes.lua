-- 1 of 1 functions is the same as in llama 1.0.0 (freddylist/llama, MIT) and takes its names from there

local function includes(dictionary, value): boolean
	local dictionaryType = type(dictionary)
	assert(dictionaryType == "table", "expected a table for first argument, got " .. dictionaryType)

	for _, v in pairs(dictionary) do
		if v == value then
			return true
		end
	end

	return false
end

return includes