-- 2 of 3 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local StringifyForDisplay = {}
local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local LuauPolyfill = require(parent2.LuauPolyfill)
local Array, String = LuauPolyfill.Array, LuauPolyfill.String

local HttpService = game:GetService("HttpService")

local makeUniqueId = require(script.Parent.makeUniqueId).makeUniqueId

function replaceUndefined(source, replacement)
	if not Array.isArray(source) then
		return source
	end
	local res = {}
	for i = 1, #source do
		if source[i] == nil then
			table.insert(res, replacement)
		else
			table.insert(res, source[i])
		end
	end
	return res
end

function StringifyForDisplay.stringifyForDisplay(value)
	local undefId = makeUniqueId("stringifyForDisplay")

	return Array.join(
		String.split(HttpService:JSONEncode(replaceUndefined(value, undefId)), HttpService:JSONEncode(undefId)),
		"<undefined>"
	)
end

return StringifyForDisplay