-- 2 of 2 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local ObjMapModule = require(script.Parent.ObjMap)

local function mapValue(map, fn)
	local result = {}
	for key, value in pairs(map) do
		result[key] = fn(value, key)
	end
	return result
end

return { mapValue = mapValue }