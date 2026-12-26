-- 2 of 2 functions are the same as in llama 1.0.0 (freddylist/llama, MIT) and take their names from there

local copy = require(script.Parent.copy)

local function sort(list, comparator)
	local listType = type(list)
	assert(listType == "table", "expected a table for first argument, got " .. listType)

	local new = copy(list)

	table.sort(new, comparator)

	return new
end

return sort