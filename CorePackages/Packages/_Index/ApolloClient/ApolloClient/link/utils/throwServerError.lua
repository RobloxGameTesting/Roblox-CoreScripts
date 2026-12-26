-- 1 of 2 functions is the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and takes its names from there; others: the main chunk

local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local LuauPolyfill = require(parent2.LuauPolyfill)
local Error = LuauPolyfill.Error

local Response = require(parent.luaUtils.Response)

local ThrowServerError = {}

function ThrowServerError.throwServerError(response, result, message: string)
	local error_ = Error.new(message)
	error_.name = "ServerError"
	error_.response = response
	error_.statusCode = response.status
	error_.result = result
	error(error_)
end

return ThrowServerError