-- 1 of 1 functions is the same as in Dash 3.3.1 (Roblox/dash, MIT) and takes its names from there

local function mapFirst(input, handler)
	for index, child in ipairs(input) do
		local output = handler(child, index)
		if output ~= nil then
			return output
		end
	end
	return nil
end

return mapFirst