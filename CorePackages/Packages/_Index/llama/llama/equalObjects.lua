-- 1 of 1 functions is the same as in llama 1.0.0 (freddylist/llama, MIT) and takes its names from there

local function equalObjects(...): boolean
	for i = 1, select("#", ...) - 1 do
		if select(i, ...) ~= select(i + 1, ...) then
			return false
		end
	end

	return true
end

return equalObjects