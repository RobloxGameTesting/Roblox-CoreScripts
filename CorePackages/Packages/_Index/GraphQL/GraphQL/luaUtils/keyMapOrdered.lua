-- 1 of 2 functions is the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and takes its names from there; others: the main chunk

local parent = script.Parent.Parent.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Map = LuauPolyfill.Map

local function keyMapOrdered(list, keyFn)
	local map = Map.new()
	for i = 1, #list do
		local item = list[i]
		map:set(keyFn(item), item)
	end
	return map
end

return { keyMapOrdered = keyMapOrdered }