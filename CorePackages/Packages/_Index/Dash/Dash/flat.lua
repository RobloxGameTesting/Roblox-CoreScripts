-- 2 of 2 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there

local Dash = script.Parent
local append = require(Dash.append)
local forEach = require(Dash.forEach)

local function flat(input)
	local result = {}
	forEach(input, function(p)
		append(result, p)
	end)
	return result
end

return flat