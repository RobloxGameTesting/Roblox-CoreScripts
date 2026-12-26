-- 1 of 1 functions is the same as in llama 1.0.0 (freddylist/llama, MIT) and takes its names from there

local function find(list, value, from): number?
	local listType = type(list)
	assert(listType == "table", "expected a table for first argument, got " .. listType)

	for i = from or #list, 1, -1 do
		if list[i] == value then
			return i
		end
	end

	return nil
end

return find