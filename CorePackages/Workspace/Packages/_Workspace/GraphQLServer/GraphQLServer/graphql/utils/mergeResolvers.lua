local parent = script:FindFirstAncestor("GraphQLServer").Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean

local mergeDeep = require(script.Parent.mergeDeep)

local function mergeResolvers(list, p)
	if not list or Array.isArray(list) and #list == 0 then
		return {}
	end

	if not Array.isArray(list) then
		return list
	end

	if #list == 1 then
		return list[1] or {}
	end
	local list2 = {}

	for _, item in list do
		if Array.isArray(item) then
			item = mergeResolvers(item)
		end
		if type(item) == "table" and item then
			table.insert(list2, item)
		end
	end
	local result = mergeDeep(list2, true)
	if p and p.exclusions then
		for _, exclusion in p.exclusions do
			local v, v2 = table.unpack(exclusion:split("."), 1, 2)
			if not v2 or v2 == "*" then
				result[tostring(v)] = nil
			elseif Boolean.toJSBoolean(result[tostring(v)]) then
				result[tostring(v)][tostring(v2)] = nil
			end
		end
	end
	return result
end

return mergeResolvers