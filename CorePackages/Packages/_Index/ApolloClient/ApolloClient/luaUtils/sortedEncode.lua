-- 3 of 3 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local rootWorkspace = script.Parent.Parent.Parent

local LuauPolyfill = require(rootWorkspace.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object
local HttpService = game:GetService("HttpService")

function sortedEncode(toEncode)
	if not Array.isArray(toEncode) and typeof(toEncode) == "table" then
		local encodedKeyValues = Array.map(Array.sort(Object.keys(toEncode)), function(key)
			return HttpService:JSONEncode(key) .. ":" .. sortedEncode(toEncode[key])
		end)
		return "{" .. Array.join(encodedKeyValues, ",") .. "}"
	end
	return HttpService:JSONEncode(toEncode)
end

return { sortedEncode = sortedEncode }