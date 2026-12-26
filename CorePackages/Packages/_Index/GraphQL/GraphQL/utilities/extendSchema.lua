-- 33 of 34 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local parent = Package.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Error = LuauPolyfill.Error
local Map = LuauPolyfill.Map
local Object = LuauPolyfill.Object
local coerceToMap = LuauPolyfill.coerceToMap

local mapValueOrdered = require(Package.luaUtils.mapValueOrdered).mapValueOrdered
local null = require(Package.luaUtils.null)

local jsutils = Package.jsutils
local keyMap = require(jsutils.keyMap).keyMap
local inspect = require(jsutils.inspect).inspect
local devAssert = require(jsutils.devAssert).devAssert
local ObjMap = require(jsutils.ObjMap)

local ast = require(Package.language.ast)

local Kind = require(Package.language.kinds).Kind

local predicates = require(Package.language.predicates)
local isTypeDefinitionNode = predicates.isTypeDefinitionNode
local isTypeExtensionNode = predicates.isTypeExtensionNode

local assertValidSDLExtension = require(Package.validation.validate).assertValidSDLExtension

local getDirectiveValues = require(Package.execution.values).getDirectiveValues

local kind = Package.type
local typeSchema = require(kind.schema)

local assertSchema = typeSchema.assertSchema
local GraphQLSchema = typeSchema.GraphQLSchema
local scalars = require(kind.scalars)
local specifiedScalarTypes = scalars.specifiedScalarTypes
local isSpecifiedScalarType = scalars.isSpecifiedScalarType
local introspection = require(kind.introspection)
local introspectionTypes = introspection.introspectionTypes
local isIntrospectionType = introspection.isIntrospectionType
local directives = require(kind.directives)

local GraphQLDirective = directives.GraphQLDirective
local GraphQLDeprecatedDirective = directives.GraphQLDeprecatedDirective
local GraphQLSpecifiedByDirective = directives.GraphQLSpecifiedByDirective

local definition = require(kind.definition)

local isScalarType = definition.isScalarType
local isObjectType = definition.isObjectType
local isInterfaceType = definition.isInterfaceType
local isUnionType = definition.isUnionType
local isListType = definition.isListType
local isNonNullType = definition.isNonNullType
local isEnumType = definition.isEnumType
local isInputObjectType = definition.isInputObjectType
local GraphQLList = definition.GraphQLList
local GraphQLNonNull = definition.GraphQLNonNull
local GraphQLScalarType = definition.GraphQLScalarType

local GraphQLObjectType = definition.GraphQLObjectType

local GraphQLInterfaceType = definition.GraphQLInterfaceType

local GraphQLUnionType = definition.GraphQLUnionType

local GraphQLEnumType = definition.GraphQLEnumType

local GraphQLInputObjectType = definition.GraphQLInputObjectType

local valueFromAST = require(script.Parent.valueFromAST).valueFromAST

local stdTypeMap
local getDeprecationReason
local getSpecifiedByUrl

local function extendSchema(schema, documentAST, options)
	assertSchema(schema)

	devAssert(
		documentAST ~= nil and documentAST.kind == Kind.DOCUMENT,
		"Must provide valid Document AST."
	)

	if (options and options.assumeValid) ~= true and (options and options.assumeValidSDL) ~= true then
		assertValidSDLExtension(documentAST, schema)
	end

	local schemaConfig = schema:toConfig()
	local extendedConfig = extendSchemaImpl(schemaConfig, documentAST, options)
	return if schemaConfig == extendedConfig then schema else GraphQLSchema.new(extendedConfig)
end

function extendSchemaImpl(schemaConfig, documentAST, options)
	local typeDefs = {}

	local typeExtensionsMap = Map.new()

	local directiveDefs = {}

	local schemaDef

	local schemaExtensions = {}

	for _, def in ipairs(documentAST.definitions) do
		if def.kind == Kind.SCHEMA_DEFINITION then
			schemaDef = def
		elseif def.kind == Kind.SCHEMA_EXTENSION then
			table.insert(schemaExtensions, def)
		elseif isTypeDefinitionNode(def) then
			table.insert(typeDefs, def)
		elseif isTypeExtensionNode(def) then
			local extendedTypeName = def.name.value

			local existingTypeExtensions = typeExtensionsMap:get(extendedTypeName)
			typeExtensionsMap:set(
				extendedTypeName,
				if existingTypeExtensions then Array.concat(existingTypeExtensions, { def }) else { def }
			)
		elseif def.kind == Kind.DIRECTIVE_DEFINITION then
			table.insert(directiveDefs, def)
		end
	end

	if
		#typeExtensionsMap:keys() == 0
		and #typeDefs == 0
		and #directiveDefs == 0
		and #schemaExtensions == 0
		and schemaDef == nil
	then
		return schemaConfig
	end

	local typeMap = Map.new()

	local replaceNamedType
	local extendArg
	local extendField
	local extendScalarType
	local extendObjectType
	local extendInterfaceType
	local extendUnionType
	local extendEnumType
	local extendInputObjectType
	local buildInputFieldMap

	local buildEnumValueMap

	local buildInterfaces

	local buildUnionTypes
	local getNamedType
	local buildArgumentMap
	local buildFieldMap

	local function replaceType(type_)
		if isListType(type_) then
			return GraphQLList.new(replaceType(type_.ofType))
		end
		if isNonNullType(type_) then
			return GraphQLNonNull.new(replaceType(type_.ofType))
		end
		return replaceNamedType(type_)
	end

	function replaceNamedType(p)
		return typeMap:get(p.name)
	end

	local function replaceDirective(directive)
		local config = directive:toConfig()
		return GraphQLDirective.new(
			Object.assign(
				{},
				config,
				{ args = mapValueOrdered(coerceToMap(config.args), extendArg) }
			)
		)
	end

	local function extendNamedType(type_)
		if isIntrospectionType(type_) or isSpecifiedScalarType(type_) then
			return type_
		end

		if isScalarType(type_) then
			return extendScalarType(type_)
		end
		if isObjectType(type_) then
			return extendObjectType(type_)
		end
		if isInterfaceType(type_) then
			return extendInterfaceType(type_)
		end
		if isUnionType(type_) then
			return extendUnionType(type_)
		end
		if isEnumType(type_) then
			return extendEnumType(type_)
		end

		if isInputObjectType(type_) then
			return extendInputObjectType(type_)
		end

		assert(false, "Unexpected type: " .. inspect(type_))
	end

	function extendInputObjectType(type_)
		local config = type_:toConfig()

		local extensions = typeExtensionsMap[config.name] or {}

		return GraphQLInputObjectType.new(Object.assign({}, config, {
			fields = function()
				return Map.new(Array.concat(
					mapValueOrdered(coerceToMap(config.fields), function(field)
						return Object.assign({}, field, { type = replaceType(field.type) })
					end):entries(),
					buildInputFieldMap(extensions):entries()
				))
			end,
			extensionASTNodes = Array.concat(config.extensionASTNodes, extensions),
		}))
	end

	function extendEnumType(type_)
		local config = type_:toConfig()

		local extensions = typeExtensionsMap:get(type_.name) or {}

		return GraphQLEnumType.new(Object.assign({}, config, {
			values = Map.new(
				Array.concat(
					config.values:entries(),
					buildEnumValueMap(extensions):entries()
				)
			),
			extensionASTNodes = Array.concat(config.extensionASTNodes, extensions),
		}))
	end

	function extendScalarType(type_)
		local config = type_:toConfig()

		local extensions = typeExtensionsMap:get(config.name) or {}

		local specifiedByUrl = config.specifiedByUrl
		for _, extensionNode in ipairs(extensions) do
			specifiedByUrl = getSpecifiedByUrl(extensionNode) or specifiedByUrl
		end

		return GraphQLScalarType.new(Object.assign({}, config, {
			specifiedByUrl = specifiedByUrl,
			extensionASTNodes = Array.concat(config.extensionASTNodes, extensions),
		}))
	end

	function extendObjectType(type_)
		local config = type_:toConfig()

		local extensions = typeExtensionsMap:get(config.name) or {}

		return GraphQLObjectType.new(Object.assign({}, config, {
			interfaces = function()
				return Array.concat(
					Array.map(type_:getInterfaces(), replaceNamedType),
					buildInterfaces(extensions)
				)
			end,
			fields = function()
				return Map.new(
					Array.concat(
						mapValueOrdered(coerceToMap(config.fields), extendField):entries(),
						buildFieldMap(extensions):entries()
					)
				)
			end,
			extensionASTNodes = Array.concat(config.extensionASTNodes, extensions),
		}))
	end

	function extendInterfaceType(type_)
		local config = type_:toConfig()

		local extensions = typeExtensionsMap:get(config.name) or {}

		return GraphQLInterfaceType.new(Object.assign({}, config, {
			interfaces = function()
				return Array.concat(
					Array.map(type_:getInterfaces(), replaceNamedType),
					buildInterfaces(extensions)
				)
			end,
			fields = function()
				return Map.new(
					Array.concat(
						mapValueOrdered(coerceToMap(config.fields), extendField):entries(),
						buildFieldMap(extensions):entries()
					)
				)
			end,
			extensionASTNodes = Array.concat(config.extensionASTNodes, extensions),
		}))
	end

	function extendUnionType(type_)
		local config = type_:toConfig()

		local extensions = typeExtensionsMap:get(config.name) or {}

		return GraphQLUnionType.new(Object.assign({}, config, {
			types = function()
				return Array.concat(
					Array.map(type_:getTypes(), replaceNamedType),
					buildUnionTypes(extensions)
				)
			end,
			extensionASTNodes = Array.concat(config.extensionASTNodes, extensions),
		}))
	end

	function extendField(field)
		return Object.assign({}, field, {
			type = replaceType(field.type),

			args = if field.args then mapValueOrdered(field.args, extendArg) else nil,
		})
	end

	function extendArg(arg)
		return Object.assign({}, arg, { type = replaceType(arg.type) })
	end

	local function getOperationTypes(nodes)
		local opTypes = {}
		for _, node in ipairs(nodes) do
			local operationTypesNodes = node.operationTypes or {}

			for _, operationType in ipairs(operationTypesNodes) do
				opTypes[operationType.operation] = getNamedType(operationType.type)
			end
		end

		return opTypes
	end

	function getNamedType(node)
		local name = node.name.value

		local type_ = stdTypeMap[name] or typeMap[name]

		if type_ == nil then
			error(Error.new(('Unknown type: "%s".'):format(name)))
		end

		return type_
	end

	local function getWrappedType(node)
		if node.kind == Kind.LIST_TYPE then
			return GraphQLList.new(getWrappedType(node.type))
		end
		if node.kind == Kind.NON_NULL_TYPE then
			return GraphQLNonNull.new(getWrappedType(node.type))
		end
		return getNamedType(node)
	end

	local function buildDirective(node)
		local locations = Array.map(node.locations, function(location)
			return location.value
		end)

		return GraphQLDirective.new({
			name = node.name.value,
			description = if node.description then node.description.value else nil,
			locations = locations,
			isRepeatable = node.repeatable,
			args = buildArgumentMap(node.arguments),
			astNode = node,
		})
	end

	function buildFieldMap(nodes)
		local fieldConfigMap = Map.new()
		for _, node in ipairs(nodes) do
			local nodeFields = if node.fields then node.fields else {}

			for _, field in ipairs(nodeFields) do
				fieldConfigMap:set(field.name.value, {
					type = getWrappedType(field.type),
					description = if field.description then field.description.value else nil,
					args = buildArgumentMap(field.arguments),
					deprecationReason = getDeprecationReason(field),
					astNode = field,
				})
			end
		end
		return fieldConfigMap
	end

	function buildArgumentMap(args)
		local argsNodes = args or {}

		local argConfigMap = Map.new()
		for _, arg in ipairs(argsNodes) do
			local type_ = getWrappedType(arg.type)

			argConfigMap:set(arg.name.value, {
				type = type_,
				description = if arg.description then arg.description.value else nil,
				defaultValue = valueFromAST(arg.defaultValue, type_),
				deprecationReason = getDeprecationReason(arg),
				astNode = arg,
			})
		end
		return argConfigMap
	end

	function buildInputFieldMap(nodes)
		local inputFieldMap = Map.new()
		for _, node in ipairs(nodes) do
			local fieldsNodes = if node.fields then node.fields else {}

			for _, field in ipairs(fieldsNodes) do
				local type_ = getWrappedType(field.type)

				inputFieldMap:set(field.name.value, {
					type = type_,
					description = if field.description then field.description.value else nil,
					defaultValue = valueFromAST(field.defaultValue, type_),
					deprecationReason = getDeprecationReason(field),
					astNode = field,
				})
			end
		end
		return inputFieldMap
	end

	function buildEnumValueMap(nodes)
		local enumValueMap = Map.new()
		for _, node in ipairs(nodes) do
			local valuesNodes = if node.values then node.values else {}

			for _, value in ipairs(valuesNodes) do
				enumValueMap:set(value.name.value, {
					description = if value.description then value.description.value else nil,
					deprecationReason = getDeprecationReason(value),
					astNode = value,
				})
			end
		end
		return enumValueMap
	end

	function buildInterfaces(nodes)
		local interfaces = {}
		for _, node in ipairs(nodes) do
			if node.interfaces then
				for _, type_ in ipairs(node.interfaces) do
					table.insert(interfaces, (getNamedType(type_)))
				end
			end
		end
		return interfaces
	end

	function buildUnionTypes(nodes)
		local types = {}
		for _, node in ipairs(nodes) do
			if node.types then
				for _, type_ in ipairs(node.types) do
					table.insert(types, (getNamedType(type_)))
				end
			end
		end
		return types
	end

	local function buildType(astNode)
		local name = astNode.name.value

		local extensionASTNodes = typeExtensionsMap[name] or {}
		local astNodeKind = astNode.kind

		if astNodeKind == Kind.OBJECT_TYPE_DEFINITION then
			local allNodes = Array.concat(astNode, extensionASTNodes)

			return GraphQLObjectType.new({
				name = name,
				description = if astNode.description then astNode.description.value else nil,
				interfaces = function()
					return buildInterfaces(allNodes)
				end,
				fields = function()
					return buildFieldMap(allNodes)
				end,
				astNode = astNode,
				extensionASTNodes = extensionASTNodes,
			})
		elseif astNodeKind == Kind.INTERFACE_TYPE_DEFINITION then
			local allNodes = Array.concat(astNode, extensionASTNodes)

			return GraphQLInterfaceType.new({
				name = name,
				description = if astNode.description then astNode.description.value else nil,

				interfaces = function()
					return buildInterfaces(allNodes)
				end,
				fields = function()
					return buildFieldMap(allNodes)
				end,
				astNode = astNode,
				extensionASTNodes = extensionASTNodes,
			})
		elseif astNodeKind == Kind.ENUM_TYPE_DEFINITION then
			local allNodes = Array.concat(astNode, extensionASTNodes)

			return GraphQLEnumType.new({
				name = name,
				description = if astNode.description then astNode.description.value else nil,
				values = buildEnumValueMap(allNodes),
				astNode = astNode,
				extensionASTNodes = extensionASTNodes,
			})
		elseif astNodeKind == Kind.UNION_TYPE_DEFINITION then
			local allNodes = Array.concat(astNode, extensionASTNodes)

			return GraphQLUnionType.new({
				name = name,
				description = if astNode.description then astNode.description.value else nil,
				types = function()
					return buildUnionTypes(allNodes)
				end,

				astNode = astNode,
				extensionASTNodes = extensionASTNodes,
			})
		elseif astNodeKind == Kind.SCALAR_TYPE_DEFINITION then
			return GraphQLScalarType.new({
				name = name,
				description = if astNode.description then astNode.description.value else nil,

				specifiedByUrl = getSpecifiedByUrl(astNode),
				astNode = astNode,
				extensionASTNodes = extensionASTNodes,
			})
		elseif astNodeKind == Kind.INPUT_OBJECT_TYPE_DEFINITION then
			local allNodes = Array.concat(astNode, extensionASTNodes)

			return GraphQLInputObjectType.new({
				name = name,
				description = if astNode.description then astNode.description.value else nil,
				fields = function()
					return buildInputFieldMap(allNodes)
				end,
				astNode = astNode,
				extensionASTNodes = extensionASTNodes,
			})
		end

		assert(false, "Unexpected type definition node: " .. inspect(astNode))
	end

	for _, existingType in ipairs(schemaConfig.types) do
		typeMap:set(existingType.name, extendNamedType(existingType))
	end

	for _, typeNode in ipairs(typeDefs) do
		local name = typeNode.name.value

		typeMap:set(name, stdTypeMap[name] or buildType(typeNode))
	end

	local operationTypes = Object.assign(
		{},
		{
			query = schemaConfig.query and replaceNamedType(schemaConfig.query),
			mutation = schemaConfig.mutation and replaceNamedType(schemaConfig.mutation),
			subscription = schemaConfig.subscription and replaceNamedType(schemaConfig.subscription),
		},
		schemaDef and getOperationTypes({ schemaDef }) or {},
		getOperationTypes(schemaExtensions)
	)

	local description
	if schemaDef ~= nil and schemaDef.description ~= nil then
		description = schemaDef.description.value
	end
	local assumeValid = false
	if options ~= nil and options.assumeValid ~= nil then
		assumeValid = options.assumeValid
	end

	local schemaExtension = Object.assign(
		{},
		{ description = description },
		operationTypes,
		{
			types = typeMap:values(),
			directives = Array.concat(
				Array.map(schemaConfig.directives, replaceDirective),
				Array.map(directiveDefs, buildDirective)
			),

			astNode = schemaDef or schemaConfig.astNode,
			extensionASTNodes = Array.concat(schemaConfig.extensionASTNodes, schemaExtensions),
			assumeValid = assumeValid,
		}
	)
	schemaExtension.extensions = nil
	return schemaExtension
end

stdTypeMap = keyMap(Array.concat(specifiedScalarTypes, introspectionTypes), function(p)
	return p.name
end)

function getDeprecationReason(node)
	local deprecated = getDirectiveValues(GraphQLDeprecatedDirective, node)
	return deprecated and deprecated.reason
end

function getSpecifiedByUrl(node)
	local specifiedBy = getDirectiveValues(GraphQLSpecifiedByDirective, node)
	return specifiedBy and specifiedBy.url
end

return {
	extendSchema = extendSchema,
	extendSchemaImpl = extendSchemaImpl,
}