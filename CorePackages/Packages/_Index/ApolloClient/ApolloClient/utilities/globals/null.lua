-- 2 of 2 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent.Parent
local rootWorkspace = srcWorkspace.Parent

local LuauPolyfill = require(rootWorkspace.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean

local NULL = { __value = "null" }

return {
	NULL = NULL,
	toJSBoolean = function(value)
		return Boolean.toJSBoolean(value) and value ~= NULL
	end,
}