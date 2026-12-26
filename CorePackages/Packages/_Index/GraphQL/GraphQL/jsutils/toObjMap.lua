-- 2 of 2 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local ObjMapModule = require(script.Parent.ObjMap)

local function toObjMap(obj)
	local map = {}

	for key, value in pairs(obj) do
		map[key] = value
	end

	return map
end

return { toObjMap = toObjMap }