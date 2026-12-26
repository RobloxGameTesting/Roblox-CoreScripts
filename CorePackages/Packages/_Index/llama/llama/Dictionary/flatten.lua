-- 2 of 2 functions are the same as in llama 1.0.0 (freddylist/llama, MIT) and take their names from there

local join = require(script.Parent.join)

local function flatten(dictionary)
	local dictionaryType = type(dictionary)
	assert(dictionaryType == "table", "expected a table for first argument, got " .. dictionaryType)

	local new = {}

	for k, dictionary2 in pairs(dictionary) do
		if type(dictionary2) == "table" then
			new = join(flatten(dictionary2), new)
		else
			new[k] = dictionary2
		end
	end

	return new
end

return flatten