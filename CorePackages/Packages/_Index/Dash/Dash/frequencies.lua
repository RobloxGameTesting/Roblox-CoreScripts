-- 2 of 2 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there

local Dash = script.Parent
local Types = require(Dash.Types)
local reduce = require(Dash.reduce)

local function frequencies(p, handler)
	return reduce(p, function(acc, value, key)
		local newKey = if handler then handler(value, key) else value
		if acc[newKey] == nil then
			acc[newKey] = 1
		else
			acc[newKey] += 1
		end
		return acc
	end, {})
end

return frequencies