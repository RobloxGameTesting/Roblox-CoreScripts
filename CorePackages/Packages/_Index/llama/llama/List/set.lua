-- 1 of 1 functions is the same as in llama 1.0.0 (freddylist/llama, MIT) and takes its names from there

local function set(list, index, value)
	local listType = type(list)
	assert(listType == "table", "expected a table for first argument, got " .. listType)

	local len = #list

	assert(index <= len, "index must be less than or equal to the list length")
	assert(index >= 1, "index must be greater than or equal to 1")

	local new = {}
	local resultIndex = 1

	for i = 1, len do
		if i == index then
			new[resultIndex] = value
		else
			new[resultIndex] = list[i]
		end

		resultIndex += 1
	end

	return new
end

return set