-- 2 of 2 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there

local Dash = script.Parent
local Types = require(Dash.Types)
local insert = table.insert

local function values(input)
	local result = {}
	for _, value in input do
		insert(result, value)
	end
	return result
end

return values