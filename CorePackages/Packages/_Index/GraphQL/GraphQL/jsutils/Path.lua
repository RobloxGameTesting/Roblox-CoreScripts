-- 2 of 3 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local parent = script.Parent.Parent.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array

local Path = {}

function Path.addPath(prev, key, typename: string?)
	return {
		prev = prev,
		key = key,
		typename = typename,
	}
end

function Path.pathToArray(path)
	local flattened = {}
	local curr = path
	while curr do
		table.insert(flattened, curr.key)
		curr = curr.prev
	end
	return Array.reverse(flattened)
end

return Path