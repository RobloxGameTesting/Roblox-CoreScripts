-- 15 of 16 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local luaUtils = Package.luaUtils
local parent = Package.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Error = LuauPolyfill.Error

local NULL = require(luaUtils.null)

local luaUtilsIsNillish = require(luaUtils.isNillish)
local isNillish = luaUtilsIsNillish.isNillish
local isNotNillish = luaUtilsIsNillish.isNotNillish

local inspect = require(Package.jsutils.inspect).inspect
local devAssert = require(Package.jsutils.devAssert).devAssert
local keyValMap = require(Package.jsutils.keyValMap).keyValMap
local isObjectLike = require(Package.jsutils.isObjectLike).isObjectLike

local parseValue = require(Package.language.parser).parseValue

local schema = require(Package.type.schema)

local definition = require(Package.type.definition)

local GraphQLSchema = schema.GraphQLSchema
local GraphQLDirective = require(Package.type.directives).GraphQLDirective
local scalars = require(Package.type.scalars)
local specifiedScalarTypes = scalars.specifiedScalarTypes
local introspection2 = require(Package.type.introspection)
local introspectionTypes = introspection2.introspectionTypes
local TypeKind = introspection2.TypeKind
local isInputType = definition.isInputType
local isOutputType = definition.isOutputType
local GraphQLList = definition.GraphQLList
local GraphQLNonNull = definition.GraphQLNonNull

local GraphQLScalarType = definition.GraphQLScalarType

local GraphQLObjectType = definition.GraphQLObjectType

local GraphQLInterfaceType = definition.GraphQLInterfaceType

local GraphQLUnionType = definition.GraphQLUnionType

local GraphQLEnumType = definition.GraphQLEnumType

local GraphQLInputObjectType = definition.GraphQLInputObjectType
local assertNullableType = definition.assertNullableType
local assertObjectType = definition.assertObjectType
local assertInterfaceType = definition.assertInterfaceType

local getIntrospectionQuery = require(script.Parent.getIntrospectionQuery)

local valueFromAST = require(script.Parent.valueFromAST).valueFromAST

local function buildClientSchema(introspection, options)
	local getNamedType

	local buildScalarDef

	local buildObjectDef
	local buildInterfaceDef
	local buildUnionDef
	local buildEnumDef
	local buildInputObjectDef
	local buildFieldDefMap
	local buildField
	local buildInputValueDefMap
	local buildInputValue

	local typeMap

	local function getType(typeRef)
		if typeRef.kind == TypeKind.LIST then
			local itemRef = typeRef.ofType
			if not itemRef then
				error(Error.new("Decorated type deeper than introspection query."))
			end

			return GraphQLList.new(getType(itemRef))
		end
		if typeRef.kind == TypeKind.NON_NULL then
			local nullableRef = typeRef.ofType
			if not nullableRef then
				error(Error.new("Decorated type deeper than introspection query."))
			end
			local nullableType = getType(nullableRef)

			return GraphQLNonNull.new(assertNullableType(nullableType))
		end
		return getNamedType(typeRef)
	end

	function getNamedType(typeRef)
		local typeName = typeRef.name
		if isNillish(typeName) then
			error(Error.new(("Unknown type reference: %s."):format(inspect(typeRef))))
		end

		local type_ = typeMap:get(typeName)
		if isNillish(type_) then
			error(
				Error.new(
					("Invalid or incomplete schema, unknown type: %s. Ensure that a full introspection query is used in order to build a client schema."):format(typeName)
				)
			)
		end

		return type_
	end

	local function getObjectType(kind)
		return assertObjectType(getNamedType(kind))
	end

	local function getInterfaceType(typeRef)
		return assertInterfaceType(getNamedType(typeRef))
	end

	local function buildType(type_)
		if isNotNillish(type_) and isNotNillish(type_.name) and isNotNillish(type_.kind) then
			if type_.kind == TypeKind.SCALAR then
				return buildScalarDef(type_)
			elseif type_.kind == TypeKind.OBJECT then
				return buildObjectDef(type_)
			elseif type_.kind == TypeKind.INTERFACE then
				return buildInterfaceDef(type_)
			elseif type_.kind == TypeKind.UNION then
				return buildUnionDef(type_)
			elseif type_.kind == TypeKind.ENUM then
				return buildEnumDef(type_)
			elseif type_.kind == TypeKind.INPUT_OBJECT then
				return buildInputObjectDef(type_)
			end
		end
		local typeStr = inspect(type_)
		error(
			Error.new(
				("Invalid or incomplete introspection result. Ensure that a full introspection query is used in order to build a client schema: %s."):format(typeStr)
			)
		)
	end

	function buildScalarDef(scalarIntrospection)
		return GraphQLScalarType.new({
			name = scalarIntrospection.name,
			description = scalarIntrospection.description,
			specifiedByUrl = scalarIntrospection.specifiedByUrl,
		})
	end

	local function buildImplementationsList(implementingIntrospection)
		if implementingIntrospection.interfaces == nil and implementingIntrospection.kind == TypeKind.INTERFACE then
			return {}
		end

		if not implementingIntrospection.interfaces then
			local implementingIntrospectionStr = inspect(implementingIntrospection)
			error(
				Error.new(
					("Introspection result missing interfaces: %s."):format(
						implementingIntrospectionStr
					)
				)
			)
		end

		return Array.map(implementingIntrospection.interfaces, getInterfaceType)
	end

	function buildObjectDef(objectIntrospection)
		return GraphQLObjectType.new({
			name = objectIntrospection.name,
			description = objectIntrospection.description,
			interfaces = function()
				return buildImplementationsList(objectIntrospection)
			end,
			fields = function()
				return buildFieldDefMap(objectIntrospection)
			end,
		})
	end

	function buildInterfaceDef(interfaceIntrospection)
		return GraphQLInterfaceType.new({
			name = interfaceIntrospection.name,
			description = interfaceIntrospection.description,
			interfaces = function()
				return buildImplementationsList(interfaceIntrospection)
			end,
			fields = function()
				return buildFieldDefMap(interfaceIntrospection)
			end,
		})
	end

	function buildUnionDef(unionIntrospection)
		if not unionIntrospection.possibleTypes then
			local unionIntrospectionStr = inspect(unionIntrospection)
			error(
				Error.new(
					("Introspection result missing possibleTypes: %s."):format(
						unionIntrospectionStr
					)
				)
			)
		end

		return GraphQLUnionType.new({
			name = unionIntrospection.name,
			description = unionIntrospection.description,
			types = function()
				return Array.map(unionIntrospection.possibleTypes, getObjectType)
			end,
		})
	end

	function buildEnumDef(enumIntrospection)
		if not enumIntrospection.enumValues then
			local enumIntrospectionStr = inspect(enumIntrospection)
			error(
				Error.new(
					("Introspection result missing enumValues: %s."):format(enumIntrospectionStr)
				)
			)
		end
		return GraphQLEnumType.new({
			name = enumIntrospection.name,
			description = enumIntrospection.description,
			values = keyValMap(enumIntrospection.enumValues, function(p)
				return p.name
			end, function(p)
				return {
					description = p.description,
					deprecationReason = p.deprecationReason,
				}
			end),
		})
	end

	function buildInputObjectDef(inputObjectIntrospection)
		if not inputObjectIntrospection.inputFields then
			local inputObjectIntrospectionStr = inspect(inputObjectIntrospection)
			error(
				Error.new(
					("Introspection result missing inputFields: %s."):format(
						inputObjectIntrospectionStr
					)
				)
			)
		end
		return GraphQLInputObjectType.new({
			name = inputObjectIntrospection.name,
			description = inputObjectIntrospection.description,
			fields = function()
				return buildInputValueDefMap(inputObjectIntrospection.inputFields)
			end,
		})
	end

	function buildFieldDefMap(typeIntrospection)
		if not typeIntrospection.fields then
			error(
				Error.new(
					("Introspection result missing fields: %s."):format(inspect(typeIntrospection))
				)
			)
		end

		return keyValMap(typeIntrospection.fields, function(p)
			return p.name
		end, buildField)
	end

	function buildField(fieldIntrospection)
		local type_ = getType(fieldIntrospection.type)
		if not isOutputType(type_) then
			local typeStr = inspect(type_)
			error(
				Error.new(
					("Introspection must provide output type for fields, but received: %s."):format(
						typeStr
					)
				)
			)
		end

		if not fieldIntrospection.args then
			local fieldIntrospectionStr = inspect(fieldIntrospection)

			error(
				Error.new(
					("Introspection result missing field args: %s."):format(fieldIntrospectionStr)
				)
			)
		end

		return {
			description = fieldIntrospection.description,
			deprecationReason = fieldIntrospection.deprecationReason,
			type = type_,
			args = buildInputValueDefMap(fieldIntrospection.args),
		}
	end

	function buildInputValueDefMap(input)
		return keyValMap(input, function(p)
			return p.name
		end, buildInputValue)
	end

	function buildInputValue(inputValueIntrospection)
		local type_ = getType(inputValueIntrospection.type)
		if not isInputType(type_) then
			local typeStr = inspect(type_)
			error(
				Error.new(
					("Introspection must provide input type for arguments, but received: %s."):format(
						typeStr
					)
				)
			)
		end

		local defaultValue
		if isNotNillish(inputValueIntrospection.defaultValue) then
			defaultValue = valueFromAST(
				parseValue(inputValueIntrospection.defaultValue),
				type_
			)
		end

		return {
			description = inputValueIntrospection.description,
			type = type_,
			defaultValue = defaultValue,
			deprecationReason = inputValueIntrospection.deprecationReason,
		}
	end

	local function buildDirective(directiveIntrospection)
		if not directiveIntrospection.args then
			local directiveIntrospectionStr = inspect(directiveIntrospection)

			error(
				Error.new(
					("Introspection result missing directive args: %s."):format(
						directiveIntrospectionStr
					)
				)
			)
		end
		if not directiveIntrospection.locations then
			local directiveIntrospectionStr = inspect(directiveIntrospection)
			error(
				Error.new(
					("Introspection result missing directive locations: %s."):format(
						directiveIntrospectionStr
					)
				)
			)
		end
		return GraphQLDirective.new({
			name = directiveIntrospection.name,
			description = directiveIntrospection.description,
			isRepeatable = directiveIntrospection.isRepeatable,
			locations = Array.slice(directiveIntrospection.locations),
			args = buildInputValueDefMap(directiveIntrospection.args),
		})
	end

	devAssert(
		isObjectLike(introspection) and isObjectLike(introspection.__schema),
		('Invalid or incomplete introspection result. Ensure that you are passing "data" property of introspection response and no "errors" was returned alongside: %s.'):format(inspect(introspection))
	)

	local schemaIntrospection = introspection.__schema

	typeMap = keyValMap(schemaIntrospection.types, function(p)
		return p.name
	end, function(type_)
		return buildType(type_)
	end)

	for _, stdType in ipairs(Array.concat(specifiedScalarTypes, introspectionTypes)) do
		if typeMap:get(stdType.name) then
			typeMap:set(stdType.name, stdType)
		end
	end

	local queryType
	if isNotNillish(schemaIntrospection.queryType) then
		queryType = getObjectType(schemaIntrospection.queryType)
	else
		queryType = NULL
	end

	local mutationType
	if isNotNillish(schemaIntrospection.mutationType) then
		mutationType = getObjectType(schemaIntrospection.mutationType)
	else
		mutationType = NULL
	end

	local subscriptionType
	if isNotNillish(schemaIntrospection.subscriptionType) then
		subscriptionType = getObjectType(schemaIntrospection.subscriptionType)
	else
		subscriptionType = NULL
	end

	local directives
	if isNotNillish(schemaIntrospection.directives) then
		directives = Array.map(schemaIntrospection.directives, buildDirective)
	else
		directives = {}
	end

	return GraphQLSchema.new({
		description = schemaIntrospection.description,
		query = queryType,
		mutation = mutationType,
		subscription = subscriptionType,
		types = typeMap:values(),
		directives = directives,
		assumeValid = if options then options.assumeValid else nil,
	})
end

return { buildClientSchema = buildClientSchema }