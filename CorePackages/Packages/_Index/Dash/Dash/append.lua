-- 2 of 2 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there

local Dash = script.Parent
local None = require(Dash.None)
local forEachArgs = require(Dash.forEachArgs)
local forEach = require(Dash.forEach)
local insert = table.insert

local function append(list2, ...)
	forEachArgs(function(list)
		if list == None or list == nil then
			return
		end
		forEach(list, function(item)
			insert(list2, item)
		end)
	end, ...)
	return list2
end

return append