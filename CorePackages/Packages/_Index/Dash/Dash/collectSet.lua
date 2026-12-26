-- 2 of 2 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there

local Dash = script.Parent
local Types = require(Dash.Types)

local function collectSet(input, handler)
	local result = {}

	for key, child in input do
		local outputValue = if handler == nil then child else handler(key, child)

		if outputValue ~= nil then
			result[outputValue] = true
		end
	end
	return result
end

return collectSet