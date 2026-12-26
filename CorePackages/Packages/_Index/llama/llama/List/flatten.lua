-- 1 of 1 functions is the same as in llama 1.0.0 (freddylist/llama, MIT) and takes its names from there

local function flatten(list)
	local listType = type(list)
	assert(listType == "table", "expected a table for first argument, got " .. listType)

	local new = {}
	local index = 1

	for i = 1, #list do
		if type(list[i]) == "table" then
			local layer = flatten(list[i])

			for j = 1, #layer do
				new[index] = layer[j]
				index += 1
			end
		else
			new[index] = list[i]
			index += 1
		end
	end

	return new
end

return flatten