-- 2 of 2 functions are the same as in llama 1.0.0 (freddylist/llama, MIT) and take their names from there

local copy = require(script.Parent.copy)

local function removeKey(dictionary, ...)
	local dictionaryType = type(dictionary)
	assert(dictionaryType == "table", "expected a table for first argument, got " .. dictionaryType)

	local new = copy(dictionary)

	for i = 1, select("#", ...) do
		new[select(i, ...)] = nil
	end

	return new
end

return removeKey