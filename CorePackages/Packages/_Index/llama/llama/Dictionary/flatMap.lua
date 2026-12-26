-- 2 of 2 functions are the same as in llama 1.0.0 (freddylist/llama, MIT) and take their names from there

local join = require(script.Parent.join)

local function flatMap(dictionary, mapper)
	local dictionaryType = type(dictionary)
	assert(dictionaryType == "table", "expected a table for first argument, got " .. dictionaryType)

	local mapperType = type(mapper)
	assert(mapperType == "function", "expected a function for second argument, got " .. mapperType)

	local new = {}

	for k, dictionary2 in pairs(dictionary) do
		if type(dictionary2) == "table" then
			new = join(flatMap(dictionary2, mapper), new)
		else
			local value, key = mapper(dictionary2, k)

			new[key or k] = value
		end
	end

	return new
end

return flatMap