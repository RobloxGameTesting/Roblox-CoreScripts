-- 21 of 22 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local jsutils = Package.jsutils
local language = Package.language
local parent = Package.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array

local Map = LuauPolyfill.Map
local Object = LuauPolyfill.Object

local isNotNillish = require(Package.luaUtils.isNillish).isNotNillish

local inspect = require(jsutils.inspect).inspect
local invariant = require(jsutils.invariant).invariant

local print_ = require(language.printer).print
local DirectiveLocation = require(language.directiveLocation).DirectiveLocation
local astFromValue = require(Package.utilities.astFromValue).astFromValue
local ast = require(Package.language.ast)

local scalars = require(script.Parent.scalars)
local GraphQLString = scalars.GraphQLString
local GraphQLBoolean = scalars.GraphQLBoolean
local definition = require(script.Parent.definition)

local GraphQLList = definition.GraphQLList
local GraphQLNonNull = definition.GraphQLNonNull
local GraphQLObjectType = definition.GraphQLObjectType
local GraphQLEnumType = definition.GraphQLEnumType
local isScalarType = definition.isScalarType
local isObjectType = definition.isObjectType
local isInterfaceType = definition.isInterfaceType
local isUnionType = definition.isUnionType
local isEnumType = definition.isEnumType
local isInputObjectType = definition.isInputObjectType
local isListType = definition.isListType
local isNonNullType = definition.isNonNullType
local isAbstractType = definition.isAbstractType

local TypeKind

local __TypeKind, __Directive, __DirectiveLocation, __Type, __Field, __InputValue
local __EnumValue

local graphQLObjectType = GraphQLObjectType.new({
	name = "__Schema",
	description = "A GraphQL Schema defines the capabilities of a GraphQL server. It exposes all available types and directives on the server, as well as the entry points for query, mutation, and subscription operations.",
	fields = function()
		return Map.new({
			{
				"description",
				{
					type = GraphQLString,
					resolve = function(p)
						return p.description
					end,
				},
			},
			{
				"types",
				{
					description = "A list of all types supported by this server.",
					type = GraphQLNonNull.new(GraphQLList.new(GraphQLNonNull.new(__Type))),
					resolve = function(object)
						return object:getTypeMap():values()
					end,
				},
			},
			{
				"queryType",
				{
					description = "The type that query operations will be rooted at.",
					type = GraphQLNonNull.new(__Type),
					resolve = function(object)
						return object:getQueryType()
					end,
				},
			},
			{
				"mutationType",
				{
					description = "If this server supports mutation, the type that mutation operations will be rooted at.",
					type = __Type,
					resolve = function(object)
						return object:getMutationType()
					end,
				},
			},
			{
				"subscriptionType",
				{
					description = "If this server support subscription, the type that subscription operations will be rooted at.",
					type = __Type,
					resolve = function(object)
						return object:getSubscriptionType()
					end,
				},
			},
			{
				"directives",
				{
					description = "A list of all directives supported by this server.",
					type = GraphQLNonNull.new(GraphQLList.new(GraphQLNonNull.new(__Directive))),
					resolve = function(object)
						return object:getDirectives()
					end,
				},
			},
		})
	end,
})

__Directive = GraphQLObjectType.new({
	name = "__Directive",
	description = [[
A Directive provides a way to describe alternate runtime execution and type validation behavior in a GraphQL document.

In some cases, you need to provide options to alter GraphQL's execution behavior in ways field arguments will not suffice, such as conditionally including or skipping a field. Directives provide this by describing additional information to the executor.]],
	fields = function()
		return Map.new({
			{
				"name",
				{
					type = GraphQLNonNull.new(GraphQLString),
					resolve = function(p)
						return p.name
					end,
				},
			},
			{
				"description",
				{
					type = GraphQLString,
					resolve = function(p)
						return p.description
					end,
				},
			},
			{
				"isRepeatable",
				{
					type = GraphQLNonNull.new(GraphQLBoolean),
					resolve = function(p)
						return p.isRepeatable
					end,
				},
			},
			{
				"locations",
				{
					type = GraphQLNonNull.new(
						GraphQLList.new(GraphQLNonNull.new(__DirectiveLocation))
					),
					resolve = function(p)
						return p.locations
					end,
				},
			},
			{
				"args",
				{
					type = GraphQLNonNull.new(GraphQLList.new(GraphQLNonNull.new(__InputValue))),
					resolve = function(p)
						return p.args
					end,
				},
			},
		})
	end,
})

__DirectiveLocation = GraphQLEnumType.new({
	name = "__DirectiveLocation",
	description = "A Directive can be adjacent to many parts of the GraphQL language, a __DirectiveLocation describes one such possible adjacencies.",
	values = Map.new({
		{
			"QUERY",
			{
				value = DirectiveLocation.QUERY,
				description = "Location adjacent to a query operation.",
			},
		},
		{
			"MUTATION",
			{
				value = DirectiveLocation.MUTATION,
				description = "Location adjacent to a mutation operation.",
			},
		},
		{
			"SUBSCRIPTION",
			{
				value = DirectiveLocation.SUBSCRIPTION,
				description = "Location adjacent to a subscription operation.",
			},
		},
		{
			"FIELD",
			{
				value = DirectiveLocation.FIELD,
				description = "Location adjacent to a field.",
			},
		},
		{
			"FRAGMENT_DEFINITION",
			{
				value = DirectiveLocation.FRAGMENT_DEFINITION,
				description = "Location adjacent to a fragment definition.",
			},
		},
		{
			"FRAGMENT_SPREAD",
			{
				value = DirectiveLocation.FRAGMENT_SPREAD,
				description = "Location adjacent to a fragment spread.",
			},
		},
		{
			"INLINE_FRAGMENT",
			{
				value = DirectiveLocation.INLINE_FRAGMENT,
				description = "Location adjacent to an inline fragment.",
			},
		},
		{
			"VARIABLE_DEFINITION",
			{
				value = DirectiveLocation.VARIABLE_DEFINITION,
				description = "Location adjacent to a variable definition.",
			},
		},
		{
			"SCHEMA",
			{
				value = DirectiveLocation.SCHEMA,
				description = "Location adjacent to a schema definition.",
			},
		},
		{
			"SCALAR",
			{
				value = DirectiveLocation.SCALAR,
				description = "Location adjacent to a scalar definition.",
			},
		},
		{
			"OBJECT",
			{
				value = DirectiveLocation.OBJECT,
				description = "Location adjacent to an object type definition.",
			},
		},
		{
			"FIELD_DEFINITION",
			{
				value = DirectiveLocation.FIELD_DEFINITION,
				description = "Location adjacent to a field definition.",
			},
		},
		{
			"ARGUMENT_DEFINITION",
			{
				value = DirectiveLocation.ARGUMENT_DEFINITION,
				description = "Location adjacent to an argument definition.",
			},
		},
		{
			"INTERFACE",
			{
				value = DirectiveLocation.INTERFACE,
				description = "Location adjacent to an interface definition.",
			},
		},
		{
			"UNION",
			{
				value = DirectiveLocation.UNION,
				description = "Location adjacent to a union definition.",
			},
		},
		{
			"ENUM",
			{
				value = DirectiveLocation.ENUM,
				description = "Location adjacent to an enum definition.",
			},
		},
		{
			"ENUM_VALUE",
			{
				value = DirectiveLocation.ENUM_VALUE,
				description = "Location adjacent to an enum value definition.",
			},
		},
		{
			"INPUT_OBJECT",
			{
				value = DirectiveLocation.INPUT_OBJECT,
				description = "Location adjacent to an input object type definition.",
			},
		},
		{
			"INPUT_FIELD_DEFINITION",
			{
				value = DirectiveLocation.INPUT_FIELD_DEFINITION,
				description = "Location adjacent to an input object field definition.",
			},
		},
	}),
})

__Type = GraphQLObjectType.new({
	name = "__Type",
	description = [[
The fundamental unit of any GraphQL Schema is the type. There are many kinds of types in GraphQL as represented by the `__TypeKind` enum.

Depending on the kind of a type, certain fields describe information about that type. Scalar types provide no information beyond a name, description and optional `specifiedByUrl`, while Enum types provide their values. Object and Interface types provide the fields they describe. Abstract types, Union and Interface, provide the Object types possible at runtime. List and NonNull types compose other types.]],
	fields = function()
		return Map.new({
			{
				"kind",
				{
					type = GraphQLNonNull.new(__TypeKind),
					resolve = function(type_)
						if isScalarType(type_) then
							return TypeKind.SCALAR
						end
						if isObjectType(type_) then
							return TypeKind.OBJECT
						end
						if isInterfaceType(type_) then
							return TypeKind.INTERFACE
						end
						if isUnionType(type_) then
							return TypeKind.UNION
						end
						if isEnumType(type_) then
							return TypeKind.ENUM
						end
						if isInputObjectType(type_) then
							return TypeKind.INPUT_OBJECT
						end
						if isListType(type_) then
							return TypeKind.LIST
						end

						if isNonNullType(type_) then
							return TypeKind.NON_NULL
						end

						invariant(false, ('Unexpected type: "%s".'):format(inspect(type_)))
						assert(false)
					end,
				},
			},
			{
				"name",
				{
					type = GraphQLString,
					resolve = function(type_)
						return if type_.name ~= nil then type_.name else nil
					end,
				},
			},
			{
				"description",
				{
					type = GraphQLString,
					resolve = function(type_)
						return if type_.description ~= nil then type_.description else nil
					end,
				},
			},
			{
				"specifiedByUrl",
				{
					type = GraphQLString,
					resolve = function(obj)
						return if obj.specifiedByUrl ~= nil then obj.specifiedByUrl else nil
					end,
				},
			},
			{
				"fields",
				{
					type = GraphQLList.new(GraphQLNonNull.new(__Field)),
					args = {
						includeDeprecated = {
							type = GraphQLBoolean,
							defaultValue = false,
						},
					},
					resolve = function(type_, args)
						local includeDeprecated = args.includeDeprecated
						if isObjectType(type_) or isInterfaceType(type_) then
							local fields = type_:getFields():values()

							return includeDeprecated and fields or Array.filter(fields, function(field)
								return field.deprecationReason == nil
							end)
						end
					end,
				},
			},

			{
				"interfaces",
				{
					type = GraphQLList.new(GraphQLNonNull.new(__Type)),
					resolve = function(type_)
						if isObjectType(type_) or isInterfaceType(type_) then
							return type_:getInterfaces()
						end
					end,
				},
			},

			{
				"possibleTypes",
				{
					type = GraphQLList.new(GraphQLNonNull.new(__Type)),
					resolve = function(type_, _args, _context, _ref)
						local schema = _ref.schema

						if isAbstractType(type_) then
							return schema:getPossibleTypes(type_)
						end
						return nil
					end,
				},
			},
			{
				"enumValues",
				{
					type = GraphQLList.new(GraphQLNonNull.new(__EnumValue)),
					args = {
						includeDeprecated = {
							type = GraphQLBoolean,
							defaultValue = false,
						},
					},
					resolve = function(type_, args)
						local includeDeprecated = args.includeDeprecated

						if isEnumType(type_) then
							local values = type_:getValues()

							return includeDeprecated and values or Array.filter(values, function(value)
								return value.deprecationReason == nil
							end)
						end
					end,
				},
			},

			{
				"inputFields",
				{
					type = GraphQLList.new(GraphQLNonNull.new(__InputValue)),
					args = {
						includeDeprecated = {
							type = GraphQLBoolean,
							defaultValue = false,
						},
					},
					resolve = function(type_, args)
						local includeDeprecated = args.includeDeprecated

						if isInputObjectType(type_) then
							local values = type_:getFields():values()

							return includeDeprecated and values or Array.filter(values, function(value)
								return value.deprecationReason == nil
							end)
						end
					end,
				},
			},

			{
				"ofType",
				{
					type = __Type,
					resolve = function(type_)
						return if type_.ofType ~= nil then type_.ofType else nil
					end,
				},
			},
		})
	end,
})

__Field = GraphQLObjectType.new({
	name = "__Field",
	description = "Object and Interface types are described by a list of Fields, each of which has a name, potentially a list of arguments, and a return type.",
	fields = function()
		return Map.new({
			{
				"name",
				{
					type = GraphQLNonNull.new(GraphQLString),
					resolve = function(p)
						return p.name
					end,
				},
			},
			{
				"description",
				{
					type = GraphQLString,
					resolve = function(p)
						return p.description
					end,
				},
			},
			{
				"args",
				{
					type = GraphQLNonNull.new(GraphQLList.new(GraphQLNonNull.new(__InputValue))),
					args = {
						includeDeprecated = {
							type = GraphQLBoolean,
							defaultValue = false,
						},
					},
					resolve = function(field, args)
						local includeDeprecated = args.includeDeprecated

						if includeDeprecated then
							return field.args
						end
						return (Array.filter(field.args, function(arg)
							return arg.deprecationReason == nil
						end))
					end,
				},
			},
			{
				"type",
				{
					type = GraphQLNonNull.new(__Type),
					resolve = function(p)
						return p.type
					end,
				},
			},
			{
				"isDeprecated",
				{
					type = GraphQLNonNull.new(GraphQLBoolean),
					resolve = function(p)
						return isNotNillish(p.deprecationReason)
					end,
				},
			},
			{
				"deprecationReason",
				{
					type = GraphQLString,
					resolve = function(p)
						return p.deprecationReason
					end,
				},
			},
		})
	end,
})

__InputValue = GraphQLObjectType.new({
	name = "__InputValue",
	description = "Arguments provided to Fields or Directives and the input fields of an InputObject are represented as Input Values which describe their type and optionally a default value.",
	fields = function()
		return Map.new({
			{
				"name",
				{
					type = GraphQLNonNull.new(GraphQLString),
					resolve = function(p)
						return p.name
					end,
				},
			},
			{
				"description",
				{
					type = GraphQLString,
					resolve = function(p)
						return p.description
					end,
				},
			},
			{
				"type",
				{
					type = GraphQLNonNull.new(__Type),
					resolve = function(p)
						return p.type
					end,
				},
			},
			{
				"defaultValue",
				{
					type = GraphQLString,
					description = "A GraphQL-formatted string representing the default value for this input value.",
					resolve = function(inputValue)
						local type_, defaultValue = inputValue.type, inputValue.defaultValue
						local valueAST = astFromValue(defaultValue, type_)

						return if valueAST then print_(valueAST) else nil
					end,
				},
			},
			{
				"isDeprecated",
				{
					type = GraphQLNonNull.new(GraphQLBoolean),
					resolve = function(p)
						return isNotNillish(p.deprecationReason)
					end,
				},
			},
			{
				"deprecationReason",
				{
					type = GraphQLString,
					resolve = function(p)
						return p.deprecationReason
					end,
				},
			},
		})
	end,
})

__EnumValue = GraphQLObjectType.new({
	name = "__EnumValue",
	description = "One possible value for a given Enum. Enum values are unique values, not a placeholder for a string or numeric value. However an Enum value is returned in a JSON response as a string.",
	fields = function()
		return Map.new({
			{
				"name",
				{
					type = GraphQLNonNull.new(GraphQLString),
					resolve = function(p)
						return p.name
					end,
				},
			},
			{
				"description",
				{
					type = GraphQLString,
					resolve = function(p)
						return p.description
					end,
				},
			},
			{
				"isDeprecated",
				{
					type = GraphQLNonNull.new(GraphQLBoolean),
					resolve = function(p)
						return isNotNillish(p.deprecationReason)
					end,
				},
			},
			{
				"deprecationReason",
				{
					type = GraphQLString,
					resolve = function(p)
						return p.deprecationReason
					end,
				},
			},
		})
	end,
})

TypeKind = Object.freeze({
	SCALAR = "SCALAR",
	OBJECT = "OBJECT",
	INTERFACE = "INTERFACE",
	UNION = "UNION",
	ENUM = "ENUM",
	INPUT_OBJECT = "INPUT_OBJECT",
	LIST = "LIST",
	NON_NULL = "NON_NULL",
})

__TypeKind = GraphQLEnumType.new({
	name = "__TypeKind",
	description = "An enum describing what kind of type a given `__Type` is.",
	values = Map.new({
		{
			"SCALAR",
			{
				value = TypeKind.SCALAR,
				description = "Indicates this type is a scalar.",
			},
		},
		{
			"OBJECT",
			{
				value = TypeKind.OBJECT,
				description = "Indicates this type is an object. `fields` and `interfaces` are valid fields.",
			},
		},
		{
			"INTERFACE",
			{
				value = TypeKind.INTERFACE,
				description = "Indicates this type is an interface. `fields`, `interfaces`, and `possibleTypes` are valid fields.",
			},
		},
		{
			"UNION",
			{
				value = TypeKind.UNION,
				description = "Indicates this type is a union. `possibleTypes` is a valid field.",
			},
		},
		{
			"ENUM",
			{
				value = TypeKind.ENUM,
				description = "Indicates this type is an enum. `enumValues` is a valid field.",
			},
		},
		{
			"INPUT_OBJECT",
			{
				value = TypeKind.INPUT_OBJECT,
				description = "Indicates this type is an input object. `inputFields` is a valid field.",
			},
		},
		{
			"LIST",
			{
				value = TypeKind.LIST,
				description = "Indicates this type is a list. `ofType` is a valid field.",
			},
		},
		{
			"NON_NULL",
			{
				value = TypeKind.NON_NULL,
				description = "Indicates this type is a non-null. `ofType` is a valid field.",
			},
		},
	}),
})

local SchemaMetaFieldDef = {
	name = "__schema",
	type = GraphQLNonNull.new(graphQLObjectType),
	description = "Access the current type schema of this server.",
	args = {},
	resolve = function(_, _, _, p)
		return p.schema
	end,
	deprecationReason = nil,
	extensions = nil,
	astNode = nil,
}

local TypeMetaFieldDef = {
	name = "__type",
	type = __Type,
	description = "Request the type information of a single type.",
	args = {
		{
			name = "name",
			description = nil,
			type = GraphQLNonNull.new(GraphQLString),
			defaultValue = nil,
			deprecationReason = nil,
			extensions = nil,
			astNode = nil,
		},
	},
	resolve = function(_source, args, _context, _ref)
		local name = args.name
		local schema = _ref.schema

		return schema:getType(name)
	end,
	deprecationReason = nil,
	extensions = nil,
	astNode = nil,
}

local TypeNameMetaFieldDef = {
	name = "__typename",
	type = GraphQLNonNull.new(GraphQLString),
	description = "The name of the current Object type at runtime.",
	args = {},
	resolve = function(_source, _args, _context, _ref)
		local parentType = _ref.parentType

		return parentType.name
	end,
	deprecationReason = nil,
	extensions = nil,
	astNode = nil,
}

local introspectionTypes = Object.freeze({
	graphQLObjectType,
	__Directive,
	__DirectiveLocation,
	__Type,
	__Field,
	__InputValue,
	__EnumValue,
	__TypeKind,
})

local function isIntrospectionType(type_)
	return Array.some(introspectionTypes, function(currentType_): boolean
		local name = currentType_.name
		return type_.name == name
	end)
end

return {
	introspectionTypes = introspectionTypes,
	isIntrospectionType = isIntrospectionType,
	TypeNameMetaFieldDef = TypeNameMetaFieldDef,
	TypeMetaFieldDef = TypeMetaFieldDef,
	SchemaMetaFieldDef = SchemaMetaFieldDef,
	TypeKind = TypeKind,
	__TypeKind = __TypeKind,
	__Schema = graphQLObjectType,
	__Directive = __Directive,
	__DirectiveLocation = __DirectiveLocation,
	__Type = __Type,
	__Field = __Field,
	__InputValue = __InputValue,
	__EnumValue = __EnumValue,
}