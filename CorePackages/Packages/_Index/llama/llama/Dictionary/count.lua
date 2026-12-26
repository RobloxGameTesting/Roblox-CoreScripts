-- 1 of 1 functions is the same as in llama 1.0.0 (freddylist/llama, MIT) and takes its names from there

local function alwaysTrue(): boolean
	return true
end

local function count(dictionary, predicate)
	local dictionaryType = type(dictionary)
	assert(dictionaryType == "table", "expected a table for first argument, got " .. dictionaryType)

	local counter = 0

	predicate = predicate or alwaysTrue

	for k, v in pairs(dictionary) do
		if predicate(v, k) then
			counter += 1
		end
	end

	return counter
end

return count