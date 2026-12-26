-- 4 of 4 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent.Parent
local rootWorkspace = srcWorkspace.Parent

local LuauPolyfill = require(rootWorkspace.LuauPolyfill)
local Array = LuauPolyfill.Array
local Error = LuauPolyfill.Error

local Response = require(srcWorkspace.luaUtils.Response)

local HttpService = game:GetService("HttpService")

local exports = {}

local coreTypesModule = require(script.Parent.Parent.core.types)

local throwServerError = require(script.Parent.Parent.utils).throwServerError
local hasOwnProperty = require(srcWorkspace.luaUtils.hasOwnProperty)

function exports.parseAndCheckHttpResponse(operations)
	return function(response)
		return response:text()
			:andThen(function(bodyText: string)
				local ok, result = pcall(function()
					return HttpService:JSONDecode(bodyText), true
				end)
				if not ok then
					local parseError = Error.new(result)
					parseError.name = "ServerParseError"
					parseError.response = response
					parseError.statusCode = response.status
					parseError.bodyText = bodyText
					error(parseError)
				end

				return result
			end)
			:andThen(function(result)
				if response.status ~= nil and response.status >= 300 then
					throwServerError(
						response,
						result,
						("Response not successful: Received status code %s"):format(tostring(response.status))
					)
				end

				if
					not Array.isArray(result)
					and not hasOwnProperty(result, "data")
					and not hasOwnProperty(result, "errors")
				then
					throwServerError(
						response,
						result,
						("Server response was missing for query '%s'."):format(
							Array.isArray(operations) and Array.join(
								Array.map(operations, function(operation)
									return operation.operationName
								end),
								", "
							) or operations.operationName
						)
					)
				end

				return result
			end)
	end
end

return exports