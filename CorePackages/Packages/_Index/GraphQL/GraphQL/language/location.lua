-- 2 of 2 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local Packages = script.Parent.Parent.Parent
local String = require(Packages.LuauPolyfill).String

local source2 = require(script.Parent.source)

local function getLocation(source, position: number)
	local terms = { "\r\n", "\r", "\n" }
	local line = 1
	local column = position
	local match = String.findOr(source.body, terms)
	while match ~= nil and match.index < position do
		local init = match.index + string.len(match.match)
		line += 1
		column = position + 1 - init
		match = String.findOr(source.body, terms, init)
	end

	return { line = line, column = column }
end

return { getLocation = getLocation }