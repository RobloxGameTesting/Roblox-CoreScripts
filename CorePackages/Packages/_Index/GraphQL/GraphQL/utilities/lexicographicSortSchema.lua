-- 10 of 11 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local parent = Package.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Map = LuauPolyfill.Map
local Object = LuauPolyfill.Object

local inspect = require(Package.jsutils.inspect).inspect
local invariant = require(Package.jsutils.invariant).invariant
local keyValMap = require(Package.jsutils.keyValMap).keyValMap
local naturalCompare = require(Package.jsutils.naturalCompare).naturalCompare

local typeSchema = require(Package.type.schema)
local GraphQLSchema = typeSchema.GraphQLSchema

local directives = require(Package.type.directives)
local GraphQLDirective = directives.GraphQLDirective

local definition = require(Package.type.definition)

local ast = require(Package.language.ast)

local isIntrospectionType = require(Package.type.introspection).isIntrospectionType
local GraphQLList = definition.GraphQLList
local GraphQLNonNull = definition.GraphQLNonNull
local GraphQLObjectType = definition.GraphQLObjectType
local GraphQLInterfaceType = definition.GraphQLInterfaceType
local GraphQLUnionType = definition.GraphQLUnionType
local GraphQLEnumType = definition.GraphQLEnumType
local GraphQLInputObjectType = definition.GraphQLInputObjectType
local isListType = definition.isListType
local isNonNullType = definition.isNonNullType
local isScalarType = definition.isScalarType
local isObjectType = definition.isObjectType
local isInterfaceType = definition.isInterfaceType
local isUnionType = definition.isUnionType
local isEnumType = definition.isEnumType
local isInputObjectType = definition.isInputObjectType

local sortObjMap, sortByName, sortBy

local function lexicographicSortSchema(schema)
	local typeMap
	local replaceNamedType, sortArgs

	local schemaConfig = schema:toConfig()

	local function replaceType(type_)
		if isListType(type_) then
			return GraphQLList.new(replaceType(type_.ofType))
		elseif isNonNullType(type_) then
			return GraphQLNonNull.new(replaceType(type_.ofType))
		end

		return replaceNamedType(type_)
	end

	function replaceNamedType(p)
		return typeMap[p.name]
	end

	local function replaceMaybeType(p)
		return if p then replaceNamedType(p) else nil
	end

	local function sortDirective(directive)
		local config = directive:toConfig()

		return GraphQLDirective.new(Object.assign({}, config, {
			locations = sortBy(config.locations, function(p)
				return p
			end),
			args = sortArgs(config.args),
		}))
	end

	function sortArgs(args)
		return sortObjMap(args, function(p)
			return Object.assign({}, p, { type = replaceType(p.type) })
		end)
	end

	local function sortFields(fields)
		return sortObjMap(fields, function(field)
			return Object.assign({}, field, {
				type = replaceType(field.type),
				args = if field.args then sortArgs(field.args) else nil,
			})
		end)
	end

	local function sortInputFields(fields)
		return sortObjMap(fields, function(p)
			return Object.assign({}, p, { type = replaceType(p.type) })
		end)
	end

	local function sortTypes(array)
		return Array.map(sortByName(array), replaceNamedType)
	end

	local function sortNamedType(type_)
		if isScalarType(type_) or isIntrospectionType(type_) then
			return type_
		end
		if isObjectType(type_) then
			local config = type_:toConfig()

			return GraphQLObjectType.new(Object.assign({}, config, {
				interfaces = function()
					return sortTypes(config.interfaces)
				end,
				fields = function()
					return sortFields(config.fields)
				end,
			}))
		end
		if isInterfaceType(type_) then
			local config = type_:toConfig()

			return GraphQLInterfaceType.new(Object.assign({}, config, {
				interfaces = function()
					return sortTypes(config.interfaces)
				end,
				fields = function()
					return sortFields(config.fields)
				end,
			}))
		end
		if isUnionType(type_) then
			local config = type_:toConfig()

			return GraphQLUnionType.new(Object.assign({}, config, {
				types = function()
					return sortTypes(config.types)
				end,
			}))
		end
		if isEnumType(type_) then
			local config = type_:toConfig()

			return GraphQLEnumType.new(Object.assign({}, config, {
				values = sortObjMap(config.values, function(p)
					return p
				end),
			}))
		end

		if isInputObjectType(type_) then
			local config = type_:toConfig()

			return GraphQLInputObjectType.new(Object.assign({}, config, {
				fields = function()
					return sortInputFields(config.fields)
				end,
			}))
		end

		invariant(false, "Unexpected type: " .. inspect(type_))
		error("Unexpected type: " .. inspect(type_))
	end

	typeMap = keyValMap(sortByName(schemaConfig.types), function(p)
		return p.name
	end, sortNamedType)

	return GraphQLSchema.new(Object.assign({}, schemaConfig, {
		types = typeMap:values(),
		directives = Array.map(sortByName(schemaConfig.directives), sortDirective),
		query = replaceMaybeType(schemaConfig.query),
		mutation = replaceMaybeType(schemaConfig.mutation),
		subscription = replaceMaybeType(schemaConfig.subscription),
	}))
end

function sortObjMap(map, sortValueFn)
	local sortedMap = Map.new()

	local sortedKeys = sortBy(map:keys(), function(p)
		return p
	end)

	for _, key in ipairs(sortedKeys) do
		sortedMap[key] = sortValueFn(map[key])
	end

	return sortedMap
end

function sortByName(array)
	return sortBy(array, function(p)
		return p.name
	end)
end

function sortBy(array, mapToKey)
	return Array.sort(Array.slice(array), function(obj1, obj2)
		local key1 = mapToKey(obj1)
		local key2 = mapToKey(obj2)
		return naturalCompare(key1, key2)
	end)
end

return { lexicographicSortSchema = lexicographicSortSchema }