-- 6 of 6 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local exports = {}
local srcWorkspace = script.Parent.Parent
local rootWorkspace = srcWorkspace.Parent
local LuauPolyfill = require(rootWorkspace.LuauPolyfill)
local Array, Boolean = LuauPolyfill.Array, LuauPolyfill.Boolean

local graphqlModule = require(rootWorkspace.GraphQL)

local invariant = require(srcWorkspace.jsutils.invariant).invariant

local Map = LuauPolyfill.Map

local DocumentType = {
	Query = 0,
	Mutation = 1,
	Subscription = 2,
}
exports.DocumentType = DocumentType

local cache = Map.new(nil)
function exports.operationName(type_: number)
	local name

	if type_ == DocumentType.Query then
		name = "Query"
	elseif type_ == DocumentType.Mutation then
		name = "Mutation"
	elseif type_ == DocumentType.Subscription then
		name = "Subscription"
	end
	return name
end

function exports.parser(document)
	local cached = cache:get(document)
	if cached ~= nil then
		return cached
	end

	invariant(
		Boolean.toJSBoolean(document) and Boolean.toJSBoolean(document.kind),
		("Argument of %s passed to parser was not a valid GraphQL "):format(tostring(document))
			.. "DocumentNode. You may need to use 'graphql-tag' or another method "
			.. "to convert your operation into a document"
	)
	local fragments = Array.filter(document.definitions, function(definition)
		return definition.kind == "FragmentDefinition"
	end)

	local queries = Array.filter(document.definitions, function(x)
		return x.kind == "OperationDefinition" and x.operation == "query"
	end)

	local mutations = Array.filter(document.definitions, function(x)
		return x.kind == "OperationDefinition" and x.operation == "mutation"
	end)

	local subscriptions = Array.filter(document.definitions, function(x)
		return x.kind == "OperationDefinition" and x.operation == "subscription"
	end)

	invariant(
		#fragments == 0 or #queries ~= 0 or #mutations ~= 0 or #subscriptions ~= 0,
		"Passing only a fragment to 'graphql' is not yet supported. You must include a query, subscription or mutation as well"
	)

	invariant(
		#queries + #mutations + #subscriptions <= 1,
		"react-apollo only supports a query, subscription, or a mutation per HOC. "
			.. ("%s had %s queries, %s "):format(tostring(document), tostring(#queries), tostring(#subscriptions))
			.. ("subscriptions and %s mutations. "):format(tostring(#mutations))
			.. "You can use 'compose' to join multiple operation types to a component"
	)

	local type_ = if #queries ~= 0 then DocumentType.Query else DocumentType.Mutation

	if #queries == 0 and #mutations == 0 then
		type_ = DocumentType.Subscription
	end

	local definitions
	if #queries > 0 then
		definitions = queries
	elseif #mutations > 0 then
		definitions = mutations
	else
		definitions = subscriptions
	end

	invariant(
		#definitions == 1,
		("react-apollo only supports one definition per HOC. %s had "):format(tostring(document))
			.. ("%s definitions. "):format(tostring(#definitions))
			.. "You can use 'compose' to join multiple operation types to a component"
	)

	local definition = definitions[1]
	local variables = definition.variableDefinitions and definition.variableDefinitions or {}
	local name
	if definition.name and definition.name.kind == "Name" then
		name = definition.name.value
	else
		name = "data"
	end

	local payload = { name = name, type = type_, variables = variables }
	cache:set(document, payload)
	return payload
end

return exports