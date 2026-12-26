-- 1 of 1 functions is the same as in Dash 3.3.1 (Roblox/dash, MIT) and takes its names from there

local function defaultHandler(p)
	return p
end

local function all(input, handler): boolean
	local allHandler = handler or defaultHandler

	for key, value in input do
		if not allHandler(value, key) then
			return false
		end
	end
	return true
end

return all