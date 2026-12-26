-- 1 of 1 functions is the same as in Otter 0.1.4 (Roblox/otter, MIT) and takes its names from there

local function assign(target, ...)
	for i = 1, select("#", ...) do
		local source = select(i, ...)

		for key, value in pairs(source) do
			target[key] = value
		end
	end

	return target
end

return assign