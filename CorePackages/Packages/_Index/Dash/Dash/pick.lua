-- 2 of 2 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there

local Dash = script.Parent
local Types = require(Dash.Types)

local function pick(input, handler)
	local result = {}
	for key, child in input do
		if handler(child, key) then
			result[key] = child
		end
	end
	return result
end

return pick