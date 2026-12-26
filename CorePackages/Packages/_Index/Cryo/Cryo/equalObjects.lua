-- 1 of 1 functions is the same as in Cryo 1.1.0 (Roblox/cryo, MIT) and takes its names from there

local function equalObjects(...): boolean
	local firstObject = select(1, ...)

	for i = 2, select("#", ...) do
		if firstObject ~= select(i, ...) then
			return false
		end
	end

	return true
end

return equalObjects