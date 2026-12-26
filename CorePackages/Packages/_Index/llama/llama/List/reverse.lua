-- 1 of 1 functions is the same as in llama 1.0.0 (freddylist/llama, MIT) and takes its names from there

local function reverse(list)
	local listType = type(list)
	assert(listType == "table", "expected a table for first argument, got " .. listType)

	local new = {}

	local len = #list
	local back = len + 1

	for i = 1, len do
		new[i] = list[back - i]
	end

	return new
end

return reverse