-- 1 of 1 functions is the same as in llama 1.0.0 (freddylist/llama, MIT) and takes its names from there

local function filter(list, filterer)
	local listType = type(list)
	assert(listType == "table", "expected a table for first argument, got " .. listType)

	local filtererType = type(filterer)
	assert(filtererType == "function", "expected a function for second argument, got " .. filtererType)

	local new = {}
	local index = 1

	for i = 1, #list do
		if filterer(list[i], i) then
			new[index] = list[i]
			index += 1
		end
	end

	return new
end

return filter