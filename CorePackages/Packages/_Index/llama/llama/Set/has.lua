-- 1 of 1 functions is the same as in llama 1.0.0 (freddylist/llama, MIT) and takes its names from there

local function has(set, key): boolean
	local setType = type(set)
	assert(setType == "table", "expected a table for first argument, got " .. setType)

	assert(key ~= nil, "expected second argument to be anything but nil, got nil")

	return set[key] == true
end

return has