-- 2 of 2 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local rootWorkspace = script.Parent.Parent.Parent
local LuauPolyfill = require(rootWorkspace.LuauPolyfill)

local ObjMapModule = require(script.Parent.ObjMap)

local function keyMap(list, keyFn)
	local result = {}
	for _, item in ipairs(list) do
		result[keyFn(item)] = item
	end
	return result
end

return { keyMap = keyMap }