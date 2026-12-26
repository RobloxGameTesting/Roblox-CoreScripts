-- 1 of 1 functions is the same as in Dash 3.3.1 (Roblox/dash, MIT) and takes its names from there

local function defaultHandler(): boolean
	return true
end

local function count(input, handler)
	local counter = 0
	local countHandler = handler or defaultHandler

	for key, value in input do
		if countHandler(value, key) then
			counter += 1
		end
	end
	return counter
end

return count