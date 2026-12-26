-- 5 of 5 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local rootWorkspace = script.Parent.Parent.Parent.Parent

local LuauPolyfill = require(rootWorkspace.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object

local exports = {}

local print_ = require(rootWorkspace.GraphQL).print

local types = require(script.Parent.Parent.core.types)

local headersToLowerCase

exports.fallbackHttpConfig = {
	http = { includeQuery = true, includeExtensions = false },
	headers = {
		accept = "*/*",
		["content-type"] = "application/json",
	},
	options = { method = "POST" },
}

function exports.selectHttpOptionsAndBody(operation, fallbackConfig, ...)
	local configs = { ... }

	local options = Object.assign(
		{},
		fallbackConfig.options,
		{ headers = fallbackConfig.headers, credentials = fallbackConfig.credentials }
	)

	local http = if fallbackConfig.http ~= nil then fallbackConfig.http else {}

	Array.forEach(configs, function(config)
		options = Object.assign(
			{},
			options,
			config.options,
			{ headers = Object.assign({}, options.headers, headersToLowerCase(config.headers)) }
		)
		if Boolean.toJSBoolean(config.credentials) then
			options.credentials = config.credentials
		end

		http = Object.assign({}, http, config.http)
	end)

	local operationName = operation.operationName
	local extensions = operation.extensions
	local variables = operation.variables
	local query = operation.query
	local body = { operationName = operationName, variables = variables }

	if http.includeExtensions then
		body.extensions = extensions
	end

	if http.includeQuery then
		body.query = print_(query)
	end

	return { options = options, body = body }
end

function headersToLowerCase(headers)
	if headers ~= nil then
		local normalized = {}
		Array.forEach(Object.keys(headers), function(name: string)
			normalized[string.lower(name)] = headers[name]
		end)
		return normalized
	end
	return headers
end

return exports