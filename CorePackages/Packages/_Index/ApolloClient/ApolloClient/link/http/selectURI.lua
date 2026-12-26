-- 1 of 2 functions is the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and takes its names from there; others: the main chunk

local parent = script.Parent.Parent.Parent.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean

local SelectURI = {}

local types = require(script.Parent.Parent.core.types)

function SelectURI.selectURI(operation, fallbackURI)
	local context = operation:getContext()
	local contextURI = context.uri

	if Boolean.toJSBoolean(contextURI) then
		return contextURI
	elseif typeof(fallbackURI) == "function" then
		return fallbackURI(operation)
	end
	return Boolean.toJSBoolean(fallbackURI) and fallbackURI or "/graphql"
end

return SelectURI