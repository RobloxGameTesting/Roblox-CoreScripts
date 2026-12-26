-- 1 of 1 functions is the same as in Dash 3.3.1 (Roblox/dash, MIT) and takes its names from there

local function forEachArgs(handler, ...)
	for index = 1, select("#", ...) do
		handler(select(index, ...), index)
	end
end

return forEachArgs