-- 1 of 1 functions is the same as in llama 1.0.0 (freddylist/llama, MIT) and takes its names from there

local function union(...)
	local new = {}

	for i = 1, select("#", ...) do
		for k, _ in pairs(select(i, ...)) do
			new[k] = true
		end
	end

	return new
end

return union