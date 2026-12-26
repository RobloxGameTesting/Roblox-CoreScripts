-- 3 of 3 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there

local Dash = script.Parent
local collectSet = require(Dash.collectSet)
local forEach = require(Dash.forEach)
local Types = require(Dash.Types)

local function omit(input, keys)
	local output = {}
	local keySet = collectSet(keys)
	forEach(input, function(_, key)
		if not keySet[key] then
			output[key] = input[key]
		end
	end)
	return output
end

return omit