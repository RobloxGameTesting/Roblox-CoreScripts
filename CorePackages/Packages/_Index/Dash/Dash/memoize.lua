-- 2 of 2 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there

local Dash = script.Parent
local Types = require(Dash.Types)

local function memoize(func, resolver)
	local cache = {}

	return function(...)
		local args = { ... }

		local key = if resolver then resolver(...) else table.concat(args, "|")

		if cache[key] == nil then
			cache[key] = func(...)
		end

		return cache[key]
	end
end

return memoize