-- 1 of 1 functions is the same as in RoactRodux 0.5.1 (Roblox/roact-rodux, Apache-2.0) and takes its names from there

local function join(...)
	local result = {}

	for i = 1, select("#", ...) do
		local source = select(i, ...)
		if source ~= nil then
			for key, value in pairs(source) do
				result[key] = value
			end
		end
	end

	return result
end

return join