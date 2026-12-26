-- 1 of 2 functions is the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and takes its names from there; others: the main chunk

local parent = script.Parent.Parent
local parent2 = parent.Parent
local inspect = require(parent2.LuauPolyfill).util.inspect
local deepContains = require(script.Parent.Parent.luaUtils.deepContains)

local function toObjectContain(a, b)
	local success = deepContains(a, b)

	local message = ""
	if not success then
		message = "received tbl: " .. inspect(b) .. " expected item to be in table: " .. inspect(a)
	end

	return {
		pass = success,
		message = message,
	}
end

return toObjectContain