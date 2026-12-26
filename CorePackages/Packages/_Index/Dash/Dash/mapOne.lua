-- 1 of 1 functions is the same as in Dash 3.3.1 (Roblox/dash, MIT) and takes its names from there

local function mapOne(input, handler)
	for key, child in input do
		local output = if handler then handler(child, key) else child

		if output ~= nil then
			return output
		end
	end
	return nil
end

return mapOne