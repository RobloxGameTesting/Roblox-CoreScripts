-- 3 of 3 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there

local Dash = script.Parent
local None = require(Dash.None)
local Types = require(Dash.Types)
local forEach = require(Dash.forEach)
local forEachArgs = require(Dash.forEachArgs)

local function assign(target, ...)
	forEachArgs(function(input)
		if input == nil or input == None then
			return
		end

		forEach(input, function(value, key)
			if value == None then
				target[key] = nil
			else
				target[key] = value
			end
		end)
	end, ...)
	return target
end

return assign