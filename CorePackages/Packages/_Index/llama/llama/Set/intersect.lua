-- 1 of 1 functions is the same as in llama 1.0.0 (freddylist/llama, MIT) and takes its names from there

local function intersect(...)
	local new = {}
	local argc = select("#", ...)
	local first = select(1, ...)

	for k, _ in pairs(first) do
		local intersects = true

		for i = 2, argc do
			if select(i, ...)[k] == nil then
				intersects = false
				break
			end
		end

		if intersects then
			new[k] = true
		end
	end

	return new
end

return intersect