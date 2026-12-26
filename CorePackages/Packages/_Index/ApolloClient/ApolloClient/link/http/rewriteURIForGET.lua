-- 3 of 3 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent.Parent
local rootWorkspace = srcWorkspace.Parent

local LuauPolyfill = require(rootWorkspace.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object

local encodeURIComponent = require(srcWorkspace.luaUtils.encodeURIComponent)

local exports = {}

local serializeFetchParameter = require(script.Parent.serializeFetchParameter).serializeFetchParameter
local selectHttpOptionsAndBodyModule = require(script.Parent.selectHttpOptionsAndBody)

function exports.rewriteURIForGET(chosenURI: string, body)
	local queryParams = {}
	local function addQueryParam(key: string, value: string) -- 4 equivalent calls inferred from this helper
		table.insert(queryParams, ("%s=%s"):format(key, encodeURIComponent(value)))
	end

	if Array.indexOf(Object.keys(body), "query") ~= -1 then
		addQueryParam("query", body.query) -- inferred equivalent call
	end
	if Boolean.toJSBoolean(body.operationName) then
		addQueryParam("operationName", body.operationName) -- inferred equivalent call
	end
	if Boolean.toJSBoolean(body.variables) then
		local serializedVariables
		local ok, result = pcall(function()
			serializedVariables = serializeFetchParameter(body.variables, "Variables map", true)
		end)
		if not ok then
			return { parseError = result }
		end

		addQueryParam("variables", serializedVariables) -- inferred equivalent call
	end
	if Boolean.toJSBoolean(body.extensions) then
		local serializedExtensions
		local ok, result = pcall(function()
			serializedExtensions = serializeFetchParameter(body.extensions, "Extensions map")
		end)
		if not ok then
			return { parseError = result }
		end
		addQueryParam("extensions", serializedExtensions) -- inferred equivalent call
	end

	local fragment, preFragment = "", chosenURI
	local fragmentStart = string.find(chosenURI, "#")

	if fragmentStart ~= nil then
		fragment = string.sub(chosenURI, fragmentStart)
		preFragment = string.sub(chosenURI, 1, fragmentStart - 1)
	end

	local queryParamsPrefix = string.find(preFragment, "?") == nil and "?" or "&"
	local newURI = preFragment .. queryParamsPrefix .. Array.join(queryParams, "&") .. fragment
	return { newURI = newURI }
end

return exports