-- 1 of 2 functions is the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and takes its names from there; others: the main chunk

local parent = script.Parent.Parent.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Map = LuauPolyfill.Map

local function keyValMap(list, keyFn, valFn)
	local map = Map.new()
	for _, item in ipairs(list) do
		map:set(keyFn(item), valFn(item))
	end
	return map
end

return { keyValMap = keyValMap }