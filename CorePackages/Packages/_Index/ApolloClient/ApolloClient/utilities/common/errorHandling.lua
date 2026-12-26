-- 2 of 2 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local exports = {}
local srcWorkspace = script.Parent.Parent.Parent
local rootWorkspace = srcWorkspace.Parent
local LuauPolyfill = require(rootWorkspace.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean

local GraphQL = require(rootWorkspace.GraphQL)

function exports.graphQLResultHasError(result)
	return Boolean.toJSBoolean(result.errors) and #result.errors > 0 or false
end

return exports