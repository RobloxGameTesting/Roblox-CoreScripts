-- 4 of 5 functions are the same as in Merge 0.3.2 (Roblox, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Error = LuauPolyfill.Error
local Object = LuauPolyfill.Object
local Set = LuauPolyfill.Set

local MergeTypedefs = {}

local mergetypedefs_types = require(script.Parent["merge-typedefs_types"])

local mergeGraphQLTypes

local GraphQL = require(Package.GraphQL)

local parse = GraphQL.parse
local Kind = GraphQL.Kind
local isSchema = GraphQL.isSchema

local isDefinitionNode = GraphQL.isDefinitionNode

local utils = require(script.Parent.utils)

local defaultStringComparator = utils.defaultStringComparator
local isSourceTypes = utils.isSourceTypes
local isStringTypes = utils.isStringTypes
local mergenodes = require(script.Parent["merge-nodes"])

local mergeGraphQLNodes = mergenodes.mergeGraphQLNodes
local schemaDefSymbol = mergenodes.schemaDefSymbol

local Utils = require(Package.Utils)

local getDocumentNodeFromSchema = Utils.getDocumentNodeFromSchema

local isDocumentNode = Utils.isDocumentNode

local resetComments = Utils.resetComments
local printWithComments = Utils.printWithComments

local DEFAULT_OPERATION_TYPE_NAME_MAP = require(script.Parent["schema-def"]).DEFAULT_OPERATION_TYPE_NAME_MAP

function MergeTypedefs.mergeTypeDefs(typeSource, config)
	resetComments()
	local doc = {
		kind = Kind.DOCUMENT,
		definitions = mergeGraphQLTypes(
			typeSource,
			Object.assign(
				{},
				{
					useSchemaDefinition = true,
					forceSchemaDefinition = false,
					throwOnConflict = false,
					commentDescriptions = false,
				},
				config
			)
		),
	}

	local result = if config and config.commentDescriptions then printWithComments(doc) else doc

	resetComments()
	return result
end

local function visitTypeSources(typeSource, options, allNodes_, visitedTypeSources_)
	local allNodes = if allNodes_ ~= nil then allNodes_ else {}
	local visitedTypeSources = if visitedTypeSources_ ~= nil then visitedTypeSources_ else Set.new()

	if Boolean.toJSBoolean(
		if Boolean.toJSBoolean(typeSource) then not Boolean.toJSBoolean(visitedTypeSources:has(typeSource)) else typeSource
	) then
		visitedTypeSources:add(typeSource)
		if typeof(typeSource) == "function" then
			visitTypeSources(typeSource(), options, allNodes, visitedTypeSources)
			return allNodes
		elseif Boolean.toJSBoolean(Array.isArray(typeSource)) then
			for _, type_ in typeSource do
				visitTypeSources(type_, options, allNodes, visitedTypeSources)
			end
		elseif Boolean.toJSBoolean(isSchema(typeSource)) then
			local documentNode = getDocumentNodeFromSchema(typeSource, options)

			visitTypeSources(documentNode.definitions, options, allNodes, visitedTypeSources)
			return allNodes
		else
			local toJSBoolean = Boolean.toJSBoolean
			local ref = isStringTypes(typeSource)
			if toJSBoolean(Boolean.toJSBoolean(ref) and ref or isSourceTypes(typeSource)) then
				local documentNode = parse(typeSource, options)

				visitTypeSources(documentNode.definitions, options, allNodes, visitedTypeSources)
				return allNodes
			elseif Boolean.toJSBoolean(typeof(typeSource) == "table" and isDefinitionNode(typeSource)) then
				table.insert(allNodes, typeSource)
			else
				if isDocumentNode(typeSource) then
					visitTypeSources(
						typeSource.definitions,
						options,
						allNodes,
						visitedTypeSources
					)
					return allNodes
				end

				error(
					Error.new(
						("typeDefs must contain only strings, documents, schemas, or functions, got %s"):format(
							tostring(typeof(typeSource))
						)
					)
				)
			end
		end
	end
	return allNodes
end

function mergeGraphQLTypes(typeSource, config)
	resetComments()
	local allNodes = visitTypeSources(typeSource, config)
	local mergedNodes = mergeGraphQLNodes(allNodes, config)

	if config and Boolean.toJSBoolean(config.useSchemaDefinition) then
		local schemaDef = Boolean.toJSBoolean(mergedNodes:get(schemaDefSymbol)) and mergedNodes:get(schemaDefSymbol)
			or { kind = Kind.SCHEMA_DEFINITION, operationTypes = {} }

		local operationTypes = schemaDef.operationTypes

		for opTypeDefNodeType in DEFAULT_OPERATION_TYPE_NAME_MAP do
			local opTypeDefNode = Array.find(operationTypes, function(operationType)
				return operationType.operation == opTypeDefNodeType
			end)
			if not Boolean.toJSBoolean(opTypeDefNode) then
				local possibleRootTypeName = DEFAULT_OPERATION_TYPE_NAME_MAP[tostring(opTypeDefNodeType)]

				local existingPossibleRootType = mergedNodes:get(possibleRootTypeName)

				if existingPossibleRootType ~= nil and existingPossibleRootType.name ~= nil then
					table.insert(operationTypes, {
						kind = Kind.OPERATION_TYPE_DEFINITION,

						type = { kind = Kind.NAMED_TYPE, name = existingPossibleRootType.name },

						operation = opTypeDefNodeType,
					})
				end
			end
		end

		if
			typeof(schemaDef) == "table"
			and typeof(schemaDef.operationTypes) == "table"
			and #schemaDef.operationTypes > 0
		then
			mergedNodes:set(schemaDefSymbol, schemaDef)
		end
	end

	if
		config
		and Boolean.toJSBoolean(config.forceSchemaDefinition)
		and (
			typeof(mergedNodes:get(schemaDefSymbol)) ~= "table"
			or typeof(mergedNodes:get(schemaDefSymbol).operationTypes) ~= "table"
			or not (#mergedNodes:get(schemaDefSymbol).operationTypes > 0)
		)
	then
		mergedNodes:set(schemaDefSymbol, {
			kind = Kind.SCHEMA_DEFINITION,
			operationTypes = {
				{
					kind = Kind.OPERATION_TYPE_DEFINITION,
					operation = "query",
					type = { kind = Kind.NAMED_TYPE, name = { kind = Kind.NAME, value = "Query" } },
				},
			},
		})
	end

	local mergedNodeDefinitions = mergedNodes:values()

	if config and Boolean.toJSBoolean(config.sort) then
		local sortFn = if typeof(config.sort) == "function" then config.sort else defaultStringComparator
		Array.sort(mergedNodeDefinitions, function(a, b)
			return sortFn(
				if typeof(a.name) == "table" then a.name.value else nil,
				if typeof(b.name) == "table" then b.name.value else nil
			)
		end)
	end

	return mergedNodeDefinitions
end

MergeTypedefs.mergeGraphQLTypes = mergeGraphQLTypes
return MergeTypedefs