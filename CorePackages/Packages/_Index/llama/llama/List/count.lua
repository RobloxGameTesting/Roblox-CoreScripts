-- 1 of 1 functions is the same as in llama 1.0.0 (freddylist/llama, MIT) and takes its names from there

local function alwaysTrue(): boolean
	return true
end

local function count(list, predicate)
	local listType = type(list)
	assert(listType == "table", "expected a table for first argument, got " .. listType)

	predicate = predicate or alwaysTrue

	local counter = 0

	for i = 1, #list do
		if predicate(list[i], i) then
			counter += 1
		end
	end

	return counter
end

return count