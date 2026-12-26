-- 1 of 2 functions is the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and takes its names from there; others: the main chunk

local parent = script.Parent.Parent.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local String = LuauPolyfill.String

return function(code): string
	local hex = string.format("%x", code)

	local pre = "0000" .. hex

	local val = String.slice(pre, -4):upper()

	return '"\\u' .. val .. '"'
end