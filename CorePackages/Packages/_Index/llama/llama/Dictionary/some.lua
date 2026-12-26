-- 1 of 1 functions is the same as in llama 1.0.0 (freddylist/llama, MIT) and takes its names from there

local function some(dictionary, predicate): boolean
	local predicateType = type(predicate)
	assert(predicateType == "function", "expected a function for second argument, got " .. predicateType)

	for k, v in pairs(dictionary) do
		if predicate(v, k) then
			return true
		end
	end

	return false
end

return some