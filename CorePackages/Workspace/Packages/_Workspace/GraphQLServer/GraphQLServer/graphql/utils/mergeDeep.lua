local parent = script:FindFirstAncestor("GraphQLServer").Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Object = LuauPolyfill.Object
local Array = LuauPolyfill.Array

local function isObject(list): boolean -- 2 equivalent calls inferred from this helper
	return typeof(list) == "table" and not (Array.isArray(list) and #list > 0)
end

local function mergeDeep(list, flag: boolean?)
	local item = list[1] or {}
	local result = {}
	for _, item2 in list do
		if not isObject(item) or not isObject(item2) then -- inferred equivalent call
			continue
		end

		for k, v in item2 do
			if type(v) == "table" then
				if result[k] == nil then
					Object.assign(result, { [k] = v })
				else
					result[k] = mergeDeep({ result[k], v }, flag)
				end
			else
				Object.assign(result, { [k] = v })
			end
		end
	end

	return result
end

return mergeDeep