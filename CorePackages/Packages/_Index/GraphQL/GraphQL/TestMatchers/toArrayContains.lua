-- 2 of 2 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent
local Packages = srcWorkspace.Parent
local inspect = require(Packages.LuauPolyfill).util.inspect
local arrayContains = require(srcWorkspace.luaUtils.arrayContains)

local function toArrayContains(tbl, item, looseEquals)
	local success = arrayContains(tbl, item, looseEquals)

	local message = ""
	if not success then
		message = "received tbl: " .. inspect(item) .. " expected item to be in table: " .. inspect(tbl)
	end

	return {
		pass = success,
		message = message,
	}
end

return toArrayContains