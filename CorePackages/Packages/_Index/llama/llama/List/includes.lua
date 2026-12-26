-- 1 of 1 functions is the same as in llama 1.0.0 (freddylist/llama, MIT) and takes its names from there

local function includes(list, value): boolean
	local listType = type(list)
	assert(listType == "table", "expected a table for first argument, got " .. listType)

	for i = 1, #list do
		if list[i] == value then
			return true
		end
	end

	return false
end

return includes