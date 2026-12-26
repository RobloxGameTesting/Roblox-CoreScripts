-- 1 of 1 functions is the same as in llama 1.0.0 (freddylist/llama, MIT) and takes its names from there

local function toSet(list)
	local listType = type(list)
	assert(listType == "table", "expected a table for first argument, got " .. listType)

	local set = {}

	for i = 1, #list do
		set[list[i]] = true
	end

	return set
end

return toSet