-- 1 of 1 functions is the same as in llama 1.0.0 (freddylist/llama, MIT) and takes its names from there

local function push(list, ...)
	local listType = type(list)
	assert(listType == "table", "expected a table for first argument, got " .. listType)

	local new = {}
	local len = #list

	for i = 1, len do
		new[i] = list[i]
	end

	for i = 1, select("#", ...) do
		new[len + i] = select(i, ...)
	end

	return new
end

return push