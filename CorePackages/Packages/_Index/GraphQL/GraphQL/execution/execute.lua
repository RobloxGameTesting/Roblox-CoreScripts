-- 40 of 41 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local jsutils = Package.jsutils
local err = Package.error
local language = Package.language
local kind = Package.type
local utilities = Package.utilities
local luaUtils = Package.luaUtils
local parent = Package.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Error = LuauPolyfill.Error
local Map = LuauPolyfill.Map
local Set = LuauPolyfill.Set
local instanceof = LuauPolyfill.instanceof

local ObjMap = require(jsutils.ObjMap)

local PromiseOrValue = require(jsutils.PromiseOrValue)

local Promise = require(Package.Parent.Promise)

local NULL = require(luaUtils.null)
local isNillish = require(luaUtils.isNillish).isNillish

local inspect = require(jsutils.inspect).inspect
local memoize3 = require(jsutils.memoize3).memoize3
local invariant = require(jsutils.invariant).invariant
local devAssert = require(jsutils.devAssert).devAssert
local isPromise = require(jsutils.isPromise).isPromise
local isObjectLike = require(jsutils.isObjectLike).isObjectLike
local promiseReduce = require(jsutils.promiseReduce).promiseReduce
local promiseForObject = require(jsutils.promiseForObject).promiseForObject
local Path = require(jsutils.Path)

local addPath = Path.addPath
local pathToArray = Path.pathToArray
local isIteratableObject = require(jsutils.isIteratableObject).isIteratableObject

local formatError = require(err.formatError)

local ErrorGraphQLError = require(err.GraphQLError)

local GraphQLError = ErrorGraphQLError.GraphQLError
local locatedError = require(err.locatedError).locatedError

local ast = require(language.ast)

local Kind = require(Package.language.kinds).Kind

local schema2 = require(kind.schema)

local typeDefinition = require(kind.definition)

local assertValidSchema = require(kind.validate).assertValidSchema
local introspection = require(kind.introspection)
local SchemaMetaFieldDef = introspection.SchemaMetaFieldDef
local TypeMetaFieldDef = introspection.TypeMetaFieldDef
local TypeNameMetaFieldDef = introspection.TypeNameMetaFieldDef
local directives = require(kind.directives)
local GraphQLIncludeDirective = directives.GraphQLIncludeDirective
local GraphQLSkipDirective = directives.GraphQLSkipDirective
local isObjectType = typeDefinition.isObjectType
local isAbstractType = typeDefinition.isAbstractType
local isLeafType = typeDefinition.isLeafType
local isListType = typeDefinition.isListType
local isNonNullType = typeDefinition.isNonNullType

local typeFromAST = require(utilities.typeFromAST).typeFromAST
local getOperationRootType = require(utilities.getOperationRootType).getOperationRootType

local values = require(script.Parent.values)
local getVariableValues = values.getVariableValues
local getArgumentValues = values.getArgumentValues
local getDirectiveValues = values.getDirectiveValues

local assertValidExecutionArguments
local buildExecutionContext
local collectFields
local buildResolveInfo
local defaultTypeResolver
local defaultFieldResolver
local getFieldDef

local buildResponse
local executeOperation
local executeFieldsSerially
local executeFields
local shouldIncludeNode
local doesFragmentConditionMatch

local getFieldEntryKey
local resolveField
local handleFieldError
local completeValue
local completeListValue
local completeLeafValue
local completeAbstractValue
local ensureValidRuntimeType
local completeObjectValue
local invalidReturnTypeError
local collectAndExecuteSubfields

local collectSubfields

local function execute(args)
	local schema = args.schema
	local document = args.document
	local rootValue = args.rootValue
	local contextValue = args.contextValue
	local variableValues = args.variableValues
	local operationName = args.operationName
	local fieldResolver = args.fieldResolver
	local typeResolver = args.typeResolver

	assertValidExecutionArguments(schema, document, variableValues)

	local exeContext = buildExecutionContext(
		schema,
		document,
		rootValue,
		contextValue,
		variableValues,
		operationName,
		fieldResolver,
		typeResolver
	)

	if Array.isArray(exeContext) or not exeContext.schema then
		return { errors = exeContext }
	end

	local data = executeOperation(exeContext, exeContext.operation, rootValue)

	return buildResponse(exeContext, data)
end

local function executeSync(args)
	local result = execute(args)

	if isPromise(result) then
		error(Error.new("GraphQL execution failed to complete synchronously."))
	end

	return result
end

function buildResponse(exeContext, data)
	if isPromise(data) then
		return data:andThen(function(data)
			return buildResponse(exeContext, data)
		end)
	end

	if #exeContext.errors == 0 then
		return { data = data }
	end
	return {
		errors = exeContext.errors,
		data = data,
	}
end

function assertValidExecutionArguments(schema, document, rawVariableValues)
	devAssert(document, "Must provide document.")

	assertValidSchema(schema)

	devAssert(
		rawVariableValues == nil or isObjectLike(rawVariableValues),
		"Variables must be provided as an Object where each property is a variable value. Perhaps look to see if an unparsed JSON string was provided."
	)
end

function buildExecutionContext(
	schema,
	document,
	rootValue,
	contextValue,
	rawVariableValues,
	operationName: string?,
	fieldResolver,
	typeResolver
)
	local operation
	local fragments = {}

	for _, definition in ipairs(document.definitions) do
		if definition.kind == Kind.OPERATION_DEFINITION then
			if operationName == nil then
				if operation ~= nil then
					return { GraphQLError.new(
							"Must provide operation name if query contains multiple operations."
						) }
				end
				operation = definition
			elseif (definition.name and definition.name.value) == operationName then
				operation = definition
			end
		elseif definition.kind == Kind.FRAGMENT_DEFINITION then
			fragments[definition.name.value] = definition
		end
	end

	if not operation then
		if operationName ~= nil then
			return { GraphQLError.new(('Unknown operation named "%s".'):format(operationName)) }
		end

		return { GraphQLError.new("Must provide an operation.") }
	end

	local variableDefinitions = operation.variableDefinitions or {}

	local coercedVariableValues = getVariableValues(
		schema,
		variableDefinitions,
		rawVariableValues or {},
		{ maxErrors = 50 }
	)

	if coercedVariableValues.errors then
		return coercedVariableValues.errors
	end

	return {
		schema = schema,
		fragments = fragments,
		rootValue = rootValue,
		contextValue = contextValue,
		operation = operation,
		variableValues = coercedVariableValues.coerced,
		fieldResolver = fieldResolver or defaultFieldResolver,
		typeResolver = typeResolver or defaultTypeResolver,
		errors = {},
	}
end

function executeOperation(exeContext, operation, rootValue)
	local type_ = getOperationRootType(exeContext.schema, operation)
	local fields = collectFields(
		exeContext,
		type_,
		operation.selectionSet,
		Map.new(),
		{}
	)
	local ok, result

	if operation.operation == "mutation" then
		ok, result = pcall(executeFieldsSerially, exeContext, type_, rootValue, nil, fields)
	else
		ok, result = pcall(executeFields, exeContext, type_, rootValue, nil, fields)
	end

	if isPromise(result) then
		return result:andThen(nil, function(error_)
			table.insert(exeContext.errors, error_)
			return Promise.resolve(NULL)
		end)
	end

	if not ok then
		table.insert(exeContext.errors, result)
		return NULL
	end
	return result
end

function executeFieldsSerially(exeContext, parentType, sourceValue, path, fields)
	return promiseReduce(
		fields:keys(),
		function(results, responseName: string)
			local fieldNodes = fields[responseName]
			local fieldPath = addPath(path, responseName, parentType.name)
			local result = resolveField(exeContext, parentType, sourceValue, fieldNodes, fieldPath)

			if result == nil then
				return results
			end
			if isPromise(result) then
				return result:andThen(function(p)
					results[responseName] = p

					return results
				end)
			end

			results[responseName] = result

			return results
		end,
		{}
	)
end

function executeFields(exeContext, parentType, sourceValue, path, fields)
	local results = {}
	local containsPromise = false

	for _, responseName in ipairs(fields:keys()) do
		local fieldNodes = fields[responseName]
		local fieldPath = addPath(path, responseName, parentType.name)
		local result = resolveField(exeContext, parentType, sourceValue, fieldNodes, fieldPath)

		if result ~= nil then
			results[responseName] = result

			if isPromise(result) then
				containsPromise = true
			end
		end
	end

	if not containsPromise then
		return results
	end

	return promiseForObject(results)
end

function collectFields(exeContext, runtimeType, selectionSet, fields, visitedFragmentNames)
	for _, selection in ipairs(selectionSet.selections) do
		if selection.kind == Kind.FIELD then
			if shouldIncludeNode(exeContext, selection) then
				local name = getFieldEntryKey(selection)

				if not fields[name] then
					fields[name] = {}
				end
				table.insert(fields[name], selection)
			end
		elseif selection.kind == Kind.INLINE_FRAGMENT then
			if
				shouldIncludeNode(exeContext, selection)
				and doesFragmentConditionMatch(exeContext, selection, runtimeType)
			then
				collectFields(
					exeContext,
					runtimeType,
					selection.selectionSet,
					fields,
					visitedFragmentNames
				)
			end
		elseif selection.kind == Kind.FRAGMENT_SPREAD then
			local fragName = selection.name.value
			if not visitedFragmentNames[fragName] and shouldIncludeNode(exeContext, selection) then
				visitedFragmentNames[fragName] = true
				local fragment = exeContext.fragments[fragName]
				if fragment and doesFragmentConditionMatch(exeContext, fragment, runtimeType) then
					collectFields(
						exeContext,
						runtimeType,
						fragment.selectionSet,
						fields,
						visitedFragmentNames
					)
				end
			end
		end
	end
	return fields
end

function shouldIncludeNode(exeContext, node): boolean
	local skip = getDirectiveValues(GraphQLSkipDirective, node, exeContext.variableValues)

	if (skip and skip["if"]) == true then
		return false
	end

	local include = getDirectiveValues(GraphQLIncludeDirective, node, exeContext.variableValues)

	return (include and include["if"]) ~= false
end

function doesFragmentConditionMatch(exeContext, fragment, type_)
	local typeConditionNode = fragment.typeCondition

	if not typeConditionNode then
		return true
	end

	local conditionalType = typeFromAST(exeContext.schema, typeConditionNode)

	if conditionalType == type_ then
		return true
	end
	if isAbstractType(conditionalType) then
		return exeContext.schema:isSubType(conditionalType, type_)
	end

	return false
end

function getFieldEntryKey(node)
	return if node.alias then node.alias.value else node.name.value
end

function resolveField(exeContext, parentType, source, fieldNodes, path)
	local fieldNode = fieldNodes[1]
	local fieldName = fieldNode.name.value

	local fieldDef = getFieldDef(exeContext.schema, parentType, fieldName)

	if not fieldDef then
		return
	end

	local returnType = fieldDef.type
	local resolveFn = if fieldDef.resolve then fieldDef.resolve else exeContext.fieldResolver

	local info = buildResolveInfo(
		exeContext,
		fieldDef,
		fieldNodes,
		parentType,
		path
	)

	local ok, resultOrError = pcall(function()
		local args = getArgumentValues(
			fieldDef,
			fieldNodes[1],
			exeContext.variableValues
		)

		local contextValue = exeContext.contextValue

		local result = resolveFn(source, args, contextValue, info)

		local completed = if isPromise(result)
			then result:andThen(function(resolved)
				return completeValue(exeContext, returnType, fieldNodes, info, path, resolved)
			end)
			else completeValue(exeContext, returnType, fieldNodes, info, path, result)

		if isPromise(completed) then
			return completed:andThen(nil, function(rawError)
				local error_ = locatedError(rawError, fieldNodes, pathToArray(path))
				return handleFieldError(error_, returnType, exeContext)
			end)
		end

		return completed
	end)

	if not ok then
		local error_ = locatedError(resultOrError, fieldNodes, pathToArray(path))
		return handleFieldError(error_, returnType, exeContext)
	end

	return resultOrError
end

function buildResolveInfo(exeContext, fieldDef, fieldNodes, parentType, path)
	return {
		fieldName = fieldDef.name,
		fieldNodes = fieldNodes,
		returnType = fieldDef.type,
		parentType = parentType,
		path = path,
		schema = exeContext.schema,
		fragments = exeContext.fragments,
		rootValue = exeContext.rootValue,
		operation = exeContext.operation,
		variableValues = exeContext.variableValues,
	}
end

function handleFieldError(error_, returnType, exeContext)
	if isNonNullType(returnType) then
		error(error_)
	end

	table.insert(exeContext.errors, error_)
	return NULL
end

function completeValue(exeContext, returnType, fieldNodes, info, path, result)
	if instanceof(result, Error) then
		error(result)
	end

	if isNonNullType(returnType) then
		local completed = completeValue(
			exeContext,
			returnType.ofType,
			fieldNodes,
			info,
			path,
			result
		)

		if isNillish(completed) then
			error(
				Error.new(
					("Cannot return null for non-nullable field %s.%s."):format(
						info.parentType.name,
						info.fieldName
					)
				)
			)
		end

		return completed
	end

	if isNillish(result) then
		return NULL
	end

	if isListType(returnType) then
		return completeListValue(
			exeContext,
			returnType,
			fieldNodes,
			info,
			path,
			result
		)
	end

	if isLeafType(returnType) then
		return completeLeafValue(returnType, result)
	end

	if isAbstractType(returnType) then
		return completeAbstractValue(
			exeContext,
			returnType,
			fieldNodes,
			info,
			path,
			result
		)
	end

	if isObjectType(returnType) then
		return completeObjectValue(
			exeContext,
			returnType,
			fieldNodes,
			info,
			path,
			result
		)
	end

	invariant(false, "Cannot complete value of unexpected output type: " .. inspect(returnType))

	assert(false, "Cannot complete value of unexpected output type: " .. inspect(returnType))
end

function completeListValue(exeContext, returnType, fieldNodes, info, path, result)
	if instanceof(result, Set) then
		local iterableResult = {}
		for _, item in result do
			table.insert(iterableResult, item)
		end
		result = iterableResult
	end

	if not isIteratableObject(result) then
		error(
			GraphQLError.new(
				('Expected Iterable, but did not find one for field "%s.%s".'):format(
					info.parentType.name,
					info.fieldName
				)
			)
		)
	end

	local itemType = returnType.ofType
	local containsPromise = false

	local containsNonPromise = false

	local completedResults = Array.from(result, function(item, index)
		local itemPath = addPath(path, index, nil)

		local ok, resultOrError = pcall(function()
			local completedItem = if isPromise(item)
				then item:andThen(function(resolved)
					return completeValue(exeContext, itemType, fieldNodes, info, itemPath, resolved)
				end)
				else completeValue(
					exeContext,
					itemType,
					fieldNodes,
					info,
					itemPath,
					item
				)

			if isPromise(completedItem) then
				containsPromise = true

				return completedItem:andThen(nil, function(rawError)
					local error_ = locatedError(rawError, fieldNodes, pathToArray(itemPath))
					return handleFieldError(error_, itemType, exeContext)
				end)
			end

			containsNonPromise = true

			return completedItem
		end)

		if not ok then
			local error_ = locatedError(resultOrError, fieldNodes, pathToArray(itemPath))
			return handleFieldError(error_, itemType, exeContext)
		end

		return resultOrError
	end)

	if containsNonPromise and containsPromise then
		completedResults = Array.map(completedResults, function(value)
			return if isPromise(value) then value else Promise.resolve(value)
		end)
	end

	return if containsPromise then Promise.all(completedResults) else completedResults
end

function completeLeafValue(returnType, result)
	local serializedResult = returnType:serialize(result)

	if serializedResult == nil then
		error(
			Error.new(
				('Expected a value of type "%s" but '):format(inspect(returnType))
					.. ("received: %s"):format(inspect(result))
			)
		)
	end

	return serializedResult
end

function completeAbstractValue(exeContext, returnType, fieldNodes, info, path, result)
	local resolveTypeFn = if returnType.resolveType then returnType.resolveType else exeContext.typeResolver

	local contextValue = exeContext.contextValue
	local runtimeType = resolveTypeFn(result, contextValue, info, returnType)

	if isPromise(runtimeType) then
		return runtimeType:andThen(function(resolvedRuntimeType)
			return completeObjectValue(
				exeContext,
				ensureValidRuntimeType(
					resolvedRuntimeType,
					exeContext,
					returnType,
					fieldNodes,
					info,
					result
				),
				fieldNodes,
				info,
				path,
				result
			)
		end)
	end

	return completeObjectValue(
		exeContext,
		ensureValidRuntimeType(
			runtimeType,
			exeContext,
			returnType,
			fieldNodes,
			info,
			result
		),
		fieldNodes,
		info,
		path,
		result
	)
end

function ensureValidRuntimeType(runtimeTypeName, exeContext, returnType, fieldNodes, info, result)
	if runtimeTypeName == nil then
		error(
			GraphQLError.new(
				('Abstract type "%s" must resolve to an Object type at runtime for field "%s.%s". Either the "%s" type should provide a "resolveType" function or each possible type should provide an "isTypeOf" function.'):format(
					returnType.name,
					info.parentType.name,
					info.fieldName,
					returnType.name
				),
				fieldNodes
			)
		)
	end

	if isObjectType(runtimeTypeName) then
		error(
			GraphQLError.new(
				"Support for returning GraphQLObjectType from resolveType was removed in graphql-js@16.0.0 please return type name instead."
			)
		)
	end

	if typeof(runtimeTypeName) ~= "string" then
		error(
			GraphQLError.new(
				('Abstract type "%s" must resolve to an Object type at runtime for field "%s.%s" with '):format(
					returnType.name,
					info.parentType.name,
					info.fieldName
				)
					.. ('value %s, received "%s".'):format(
						inspect(result),
						inspect(runtimeTypeName)
					)
			)
		)
	end

	local runtimeType = exeContext.schema:getType(runtimeTypeName)
	if runtimeType == nil then
		error(
			GraphQLError.new(
				('Abstract type "%s" was resolve to a type "%s" that does not exist inside schema.'):format(
					returnType.name,
					runtimeTypeName
				),
				fieldNodes
			)
		)
	end

	if not isObjectType(runtimeType) then
		error(
			GraphQLError.new(
				('Abstract type "%s" was resolve to a non-object type "%s".'):format(
					returnType.name,
					runtimeTypeName
				),
				fieldNodes
			)
		)
	end

	if not exeContext.schema:isSubType(returnType, runtimeType) then
		error(
			GraphQLError.new(
				('Runtime Object type "%s" is not a possible type for "%s".'):format(
					runtimeType.name,
					returnType.name
				),
				fieldNodes
			)
		)
	end

	return runtimeType
end

function completeObjectValue(exeContext, returnType, fieldNodes, info, path, result)
	if returnType.isTypeOf ~= nil then
		local isTypeOf = returnType.isTypeOf(returnType, result, exeContext.contextValue, info)

		if isPromise(isTypeOf) then
			return isTypeOf:andThen(function(resolvedIsTypeOf)
				if not resolvedIsTypeOf then
					error(invalidReturnTypeError(returnType, result, fieldNodes))
				end

				return collectAndExecuteSubfields(exeContext, returnType, fieldNodes, path, result)
			end)
		end

		if not isTypeOf then
			error(invalidReturnTypeError(returnType, result, fieldNodes))
		end
	end

	return collectAndExecuteSubfields(exeContext, returnType, fieldNodes, path, result)
end

function invalidReturnTypeError(returnType, result, fieldNodes)
	return GraphQLError.new(
		('Expected value of type "%s" but got: %s.'):format(returnType.name, inspect(result)),
		fieldNodes
	)
end

function collectAndExecuteSubfields(exeContext, returnType, fieldNodes, path, result)
	local subFieldNodes = collectSubfields(exeContext, returnType, fieldNodes)
	return executeFields(exeContext, returnType, result, path, subFieldNodes)
end

local function _collectSubfields(exeContext, returnType, fieldNodes)
	local subFieldNodes = Map.new()
	local visitedFragmentNames = {}

	for _, node in ipairs(fieldNodes) do
		if node.selectionSet then
			subFieldNodes = collectFields(
				exeContext,
				returnType,
				node.selectionSet,
				subFieldNodes,
				visitedFragmentNames
			)
		end
	end

	return subFieldNodes
end

collectSubfields = memoize3(_collectSubfields)

defaultTypeResolver = function(value, contextValue, info, abstractType)
	if isObjectLike(value) and typeof(value.__typename) == "string" then
		return value.__typename
	end

	local possibleTypes = info.schema:getPossibleTypes(abstractType)
	local promisedIsTypeOfResults = {}

	for i = 1, #possibleTypes do
		local type_ = possibleTypes[i]

		if type_.isTypeOf then
			local isTypeOfResult = type_:isTypeOf(value, contextValue, info)

			if isPromise(isTypeOfResult) then
				promisedIsTypeOfResults[i] = isTypeOfResult
			elseif isTypeOfResult then
				return type_.name
			end
		end
	end

	if #promisedIsTypeOfResults > 0 then
		return Promise.all(promisedIsTypeOfResults):andThen(function(isTypeOfResults)
			for i = 1, #isTypeOfResults do
				if isTypeOfResults[i] then
					return possibleTypes[i].name
				end
			end
			return nil
		end)
	end
	return nil
end

defaultFieldResolver = function(source, args, contextValue, info)
	if isObjectLike(source) or typeof(source) == "function" then
		local property = source[info.fieldName]
		if typeof(property) == "function" then
			return source[info.fieldName](source, args, contextValue, info)
		end
		return property
	end
	return nil
end

function getFieldDef(schema, parentType, fieldName: string)
	if fieldName == SchemaMetaFieldDef.name and schema:getQueryType() == parentType then
		return SchemaMetaFieldDef
	elseif fieldName == TypeMetaFieldDef.name and schema:getQueryType() == parentType then
		return TypeMetaFieldDef
	elseif fieldName == TypeNameMetaFieldDef.name then
		return TypeNameMetaFieldDef
	end

	return parentType:getFields():get(fieldName)
end

return {
	execute = execute,
	executeSync = executeSync,
	assertValidExecutionArguments = assertValidExecutionArguments,
	buildExecutionContext = buildExecutionContext,
	collectFields = collectFields,
	buildResolveInfo = buildResolveInfo,
	getFieldDef = getFieldDef,
	defaultFieldResolver = defaultFieldResolver,
	defaultTypeResolver = defaultTypeResolver,
}