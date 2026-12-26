-- 1 of 2 functions is the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and takes its names from there; others: the main chunk

local parent = script.Parent.Parent.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Map = LuauPolyfill.Map

local function mapValueOrdered(map, fn)
	local result = Map.new()
	for _, entry in map do
		local key, value = entry[1], entry[2]
		result:set(key, fn(value, key))
	end
	return result
end

return { mapValueOrdered = mapValueOrdered }