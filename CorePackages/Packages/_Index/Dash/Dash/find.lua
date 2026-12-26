-- 1 of 1 functions is the same as in Dash 3.3.1 (Roblox/dash, MIT) and takes its names from there

local function find(input, handler)
	for key, child in input do
		if handler(child, key) then
			return child
		end
	end
	return nil
end

return find