-- 1 of 1 functions is the same as in llama 1.0.0 (freddylist/llama, MIT) and takes its names from there

local function get(list, index)
	local listType = type(list)
	assert(listType == "table", "expected a table for first argument, got " .. listType)

	local indexType = type(index)
	assert(indexType == "number" and index % 1 == 0, "expected second argument to be an integer, got " .. indexType)

	return list[index]
end

return get