-- 1 of 1 functions is the same as in llama 1.0.0 (freddylist/llama, MIT) and takes its names from there

local function add(set, ...)
	local new = {}

	for k, _ in pairs(set) do
		new[k] = true
	end

	for i = 1, select("#", ...) do
		new[select(i, ...)] = true
	end

	return new
end

return add