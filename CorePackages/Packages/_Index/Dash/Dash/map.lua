-- 2 of 2 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there

local Dash = script.Parent
local Types = require(Dash.Types)
local assertEqual = require(Dash.assertEqual)

local function map(input, handler)
	local result = {}
	for key, child in input do
		local value = handler(child, key)
		assertEqual(value == nil, false, "Returned nil from a Dash.map handler")
		result[key] = value
	end
	return result
end

return map