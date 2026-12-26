-- 2 of 2 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there

local Dash = script.Parent
local None = require(Dash.None)
local Types = require(Dash.Types)

local function union(map1, map2)
	local unioned = table.clone(map1)

	for key, value in map2 do
		if value == None then
			unioned[key] = nil
		else
			unioned[key] = value
		end
	end

	return unioned
end

return union