-- 2 of 2 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there

local Dash = script.Parent
local Types = require(Dash.Types)

local insert = table.insert

local function groupBy(input, getKey)
	local result = {}

	for key, child in input do
		local groupKey = if typeof(getKey) == "function" then getKey(child, key) else child[getKey]

		if groupKey ~= nil then
			if result[groupKey] ~= nil then
				insert(result[groupKey], child)
			else
				result[groupKey] = { child }
			end
		end
	end
	return result
end

return groupBy