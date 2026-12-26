-- 8 of 9 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local parent2 = script.Parent.Parent.Parent
local parent3 = parent2.Parent

local LuauPolyfill = require(parent3.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object
local Set = LuauPolyfill.Set

local CreateHttpLink = {}

local GraphQL = require(parent3.GraphQL)
local visit = GraphQL.visit

local ApolloLink = require(script.Parent.Parent.core).ApolloLink
local Observable = require(script.Parent.Parent.Parent.utilities).Observable
local serializeFetchParameter = require(script.Parent.serializeFetchParameter).serializeFetchParameter
local selectURI = require(script.Parent.selectURI).selectURI
local parseAndCheckHttpResponse = require(script.Parent.parseAndCheckHttpResponse).parseAndCheckHttpResponse
local checkFetcher = require(script.Parent.checkFetcher).checkFetcher
local selectHttpOptionsAndBody2 = require(script.Parent.selectHttpOptionsAndBody)
local selectHttpOptionsAndBody = selectHttpOptionsAndBody2.selectHttpOptionsAndBody
local fallbackHttpConfig = selectHttpOptionsAndBody2.fallbackHttpConfig

local createSignalIfSupported = require(script.Parent.createSignalIfSupported).createSignalIfSupported
local rewriteURIForGET = require(script.Parent.rewriteURIForGET).rewriteURIForGET
local fromError = require(script.Parent.Parent.utils).fromError

function CreateHttpLink.createHttpLink(linkOptions_)
	local linkOptions = linkOptions_
	if linkOptions == nil then
		linkOptions = {}
	end

	local uri = linkOptions.uri ~= nil and linkOptions.uri or "/graphql"
	local fetcher = linkOptions.fetch
	local includeExtensions = linkOptions.includeExtensions
	local useGETForQueries = linkOptions.useGETForQueries
	local includeUnusedVariables = linkOptions.includeUnusedVariables ~= nil and linkOptions.includeUnusedVariables
		or false
	local requestOptions = Object.assign({}, linkOptions, {
		uri = Object.None,
		fetch = Object.None,
		includeExtensions = Object.None,
		useGETForQueries = Object.None,
		includeUnusedVariables = Object.None,
	})

	checkFetcher(fetcher)

	if not Boolean.toJSBoolean(fetcher) then
		fetcher = _G.fetch
	end

	local linkConfig = {
		http = { includeExtensions = includeExtensions },
		options = requestOptions.fetchOptions,
		credentials = requestOptions.credentials,
		headers = requestOptions.headers,
	}

	return ApolloLink.new(function(_self, operation)
		local chosenURI = selectURI(operation, uri)

		local context = operation:getContext()

		local clientAwarenessHeaders = ({})

		if Boolean.toJSBoolean(context.clientAwareness) then
			local name = context.clientAwareness.name
			local version = context.clientAwareness.version
			if Boolean.toJSBoolean(name) then
				clientAwarenessHeaders["apollographql-client-name"] = name
			end
			if Boolean.toJSBoolean(version) then
				clientAwarenessHeaders["apollographql-client-version"] = version
			end
		end

		local contextHeaders = Object.assign({}, clientAwarenessHeaders, context.headers)

		local contextConfig = {
			http = context.http,
			options = context.fetchOptions,
			credentials = context.credentials,
			headers = contextHeaders,
		}

		local ref = selectHttpOptionsAndBody(operation, fallbackHttpConfig, linkConfig, contextConfig)
		local options, body = ref.options, ref.body

		if body.variables ~= nil and not includeUnusedVariables then
			local unusedNames = Set.new(Object.keys(body.variables))
			visit(operation.query, {
				Variable = function(self, node, _key, parent)
					if Boolean.toJSBoolean(parent) and parent.kind ~= "VariableDefinition" then
						unusedNames:delete(node.name.value)
					end
				end,
			})
			if Boolean.toJSBoolean(unusedNames.size) then
				body.variables = Object.assign({}, body.variables)
				unusedNames:forEach(function(key)
					body.variables[key] = nil
				end)
			end
		end

		local controller
		if not Boolean.toJSBoolean(options.signal) then
			local ref_ = createSignalIfSupported()
			local _controller, signal = ref_.controller, ref_.signal
			controller = _controller
			if Boolean.toJSBoolean(controller) then
				options.signal = signal
			end
		end

		local function definitionIsMutation(d): boolean
			return d.kind == "OperationDefinition" and d.operation == "mutation"
		end

		if
			Boolean.toJSBoolean(useGETForQueries)
			and not Array.some(operation.query.definitions, definitionIsMutation)
		then
			options.method = "GET"
		end

		if options.method == "GET" then
			local ref__ = rewriteURIForGET(chosenURI, body)
			local newURI, parseError = ref__.newURI, ref__.parseError
			if Boolean.toJSBoolean(parseError) then
				return fromError(parseError)
			end
			chosenURI = newURI
		else
			local ok, result = pcall(function()
				options.body = serializeFetchParameter(body, "Payload")
			end)
			if not ok then
				return fromError(result)
			end
		end
		return Observable.new(function(observer)
			fetcher(chosenURI, options)
				:andThen(function(response)
					operation:setContext({ response = response })
					return response
				end)
				:andThen(parseAndCheckHttpResponse(operation))
				:andThen(function(result)
					observer:next(result)
					observer:complete()
					return result
				end)
				:catch(function(err)
					if err.name == "AbortError" then
						return
					end

					if
						Boolean.toJSBoolean(err.result)
						and Boolean.toJSBoolean(err.result.errors)
						and Boolean.toJSBoolean(err.result.data)
					then
						observer:next(err.result)
					end

					observer:error(err)
				end)

			return function()
				if Boolean.toJSBoolean(controller) then
					controller:abort()
				end
			end
		end)
	end)
end

return CreateHttpLink