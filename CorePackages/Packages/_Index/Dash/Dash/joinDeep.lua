-- 3 of 3 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there

local Dash = script.Parent
local None = require(Dash.None)
local Types = require(Dash.Types)
local forEach = require(Dash.forEach)

local function joinDeep(source, delta)
	local result = table.clone(source)

	forEach(delta, function(value, key)
		if typeof(source[key]) == "table" and typeof(value) == "table" then
			result[key] = joinDeep(source[key], value)
		elseif value == None then
			result[key] = nil
		else
			result[key] = value
		end
	end)
	return result
end

return joinDeep