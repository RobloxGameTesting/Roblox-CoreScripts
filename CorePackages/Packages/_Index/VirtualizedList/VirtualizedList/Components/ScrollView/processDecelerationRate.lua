-- 1 of 1 functions is the same as in VirtualizedList 1.6.3 (jsdotlua/virtualized-list-lua, MIT) and takes its names from there

local function processDecelerationRate(decelerationRate)
	if decelerationRate == "normal" then
		return 0.985
	elseif decelerationRate == "fast" then
		return 0.9
	end

	return decelerationRate
end

return processDecelerationRate