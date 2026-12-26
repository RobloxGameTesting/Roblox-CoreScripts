-- 1 of 1 functions is the same as in llama 1.0.0 (freddylist/llama, MIT) and takes its names from there

local function toList(set)
	local new = {}
	local index = 1

	for k, _ in pairs(set) do
		new[index] = k
		index += 1
	end

	return new
end

return toList