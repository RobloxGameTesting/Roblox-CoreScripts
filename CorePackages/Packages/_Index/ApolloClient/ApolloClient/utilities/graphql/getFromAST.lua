-- 11 of 12 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local GetFromAST = {}

local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent
local LuauPolyfill = require(parent2.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean

local GraphQL = require(parent2.GraphQL)

local jsutilsInvariant = require(parent.jsutils.invariant)
local invariant = jsutilsInvariant.invariant
local InvariantError = jsutilsInvariant.InvariantError
local valueToObjectRepresentation = require(script.Parent.storeUtils).valueToObjectRepresentation

local function checkDocument(doc)
	invariant(
		doc and doc.kind == "Document",
		'Expecting a parsed GraphQL document. Perhaps you need to wrap the query string in a "gql" tag? http://docs.apollostack.com/apollo-client/core.html#gql'
	)

	local operations = Array.map(
		Array.filter(doc.definitions, function(definition)
			return definition.kind ~= "FragmentDefinition"
		end),
		function(definition)
			if definition.kind ~= "OperationDefinition" then
				error(
					InvariantError.new(
						('Schema type definitions not allowed in queries. Found: "%s"'):format(definition.kind)
					)
				)
			end
			return definition
		end
	)

	invariant(#operations <= 1, ("Ambiguous GraphQL document: contains %s operations"):format(tostring(#operations)))

	return doc
end
GetFromAST.checkDocument = checkDocument

local function getOperationDefinition(doc) -- 1 equivalent call inferred from this helper
	checkDocument(doc)
	return Array.filter(doc.definitions, function(definition)
		return definition.kind == "OperationDefinition"
	end)[1]
end
GetFromAST.getOperationDefinition = getOperationDefinition

function GetFromAST.getOperationName(doc)
	local mapped = Array.map(
		Array.filter(doc.definitions, function(definition)
			if Boolean.toJSBoolean(definition.kind == "OperationDefinition") then
				return definition.name
			end
			return definition.kind == "OperationDefinition"
		end),
		function(x)
			return Boolean.toJSBoolean(x) and Boolean.toJSBoolean(x.name) and x.name.value or nil
		end
	)

	return Boolean.toJSBoolean(mapped[1]) and mapped[1] or nil
end

function GetFromAST.getFragmentDefinitions(p)
	return (Array.filter(p.definitions, function(definition)
		return definition.kind == "FragmentDefinition"
	end))
end

function GetFromAST.getQueryDefinition(doc)
	local queryDef = getOperationDefinition(doc) -- inferred equivalent call
	invariant(Boolean.toJSBoolean(queryDef) and queryDef.operation == "query", "Must contain a query definition.")
	return queryDef
end

function GetFromAST.getFragmentDefinition(doc)
	invariant(
		doc.kind == "Document",
		'Expecting a parsed GraphQL document. Perhaps you need to wrap the query string in a "gql" tag? http://docs.apollostack.com/apollo-client/core.html#gql'
	)

	invariant(#doc.definitions <= 1, "Fragment must have exactly one definition.")

	local fragmentDef = doc.definitions[1]

	invariant(fragmentDef.kind == "FragmentDefinition", "Must be a fragment definition.")

	return fragmentDef
end

function GetFromAST.getMainDefinition(queryDoc)
	checkDocument(queryDoc)

	local fragmentDefinition

	for _, definition in ipairs(queryDoc.definitions) do
		if definition.kind == "OperationDefinition" then
			local operation = definition.operation

			if operation == "query" or operation == "mutation" or operation == "subscription" then
				return definition
			end
		end
		if definition.kind == "FragmentDefinition" and not Boolean.toJSBoolean(fragmentDefinition) then
			fragmentDefinition = definition
		end
	end

	if Boolean.toJSBoolean(fragmentDefinition) then
		return fragmentDefinition
	end

	error(InvariantError.new("Expected a parsed GraphQL query with a query, mutation, subscription, or a fragment."))
end

function GetFromAST.getDefaultValues(definition)
	local defaultValues = {}

	local defs = if definition ~= nil then definition.variableDefinitions else nil

	if defs ~= nil and #defs > 0 then
		Array.forEach(defs, function(def)
			if Boolean.toJSBoolean(def.defaultValue) then
				valueToObjectRepresentation(defaultValues, def.variable.name, def.defaultValue)
			end
		end)
	end
	return defaultValues
end

return GetFromAST