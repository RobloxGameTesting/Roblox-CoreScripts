local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array

local Error = LuauPolyfill.Error
local Object = LuauPolyfill.Object
local console = LuauPolyfill.console

local Rewire = {}
local GraphQL = require(Package.GraphQL)
local GraphQLDirective = GraphQL.GraphQLDirective

local GraphQLEnumType = GraphQL.GraphQLEnumType

local GraphQLInputObjectType = GraphQL.GraphQLInputObjectType

local GraphQLInterfaceType = GraphQL.GraphQLInterfaceType

local GraphQLList = GraphQL.GraphQLList
local GraphQLObjectType = GraphQL.GraphQLObjectType

local GraphQLNonNull = GraphQL.GraphQLNonNull
local GraphQLScalarType = GraphQL.GraphQLScalarType

local GraphQLUnionType = GraphQL.GraphQLUnionType

local isInterfaceType = GraphQL.isInterfaceType
local isEnumType = GraphQL.isEnumType
local isInputObjectType = GraphQL.isInputObjectType
local isListType = GraphQL.isListType
local isNamedType = GraphQL.isNamedType
local isNonNullType = GraphQL.isNonNullType
local isObjectType = GraphQL.isObjectType
local isScalarType = GraphQL.isScalarType
local isUnionType = GraphQL.isUnionType
local isSpecifiedScalarType = GraphQL.isSpecifiedScalarType
local isSpecifiedDirective = GraphQL.isSpecifiedDirective

local stub = require(script.Parent.stub)

local getBuiltInForStub = stub.getBuiltInForStub
local isNamedStub = stub.isNamedStub

local Map = LuauPolyfill.Map
local String = LuauPolyfill.String

function Rewire.rewireTypes(items, p)
	local map
	local map2

	local rewireArgs

	local rewireFields
	local rewireInputFields
	local rewireNamedTypes
	local rewireType
	local function rewireDirective(object)
		if isSpecifiedDirective(object) then
			return object
		end
		local config = object:toConfig()
		config.args = rewireArgs(config.args)
		return GraphQLDirective.new(config)
	end

	function rewireArgs(args)
		local map = Map.new()
		for _, arg in args do
			local entry = arg[1]

			local arg2 = args:get(entry)
			local kind = rewireType(arg2.type)
			if kind ~= nil then
				arg2.type = kind
				map:set(entry, arg2)
			end
		end
		return map
	end

	local function rewireNamedType(object)
		if isObjectType(object) then
			local config = object:toConfig()
			local result = Object.assign({}, config, {
				fields = function()
					return rewireFields(config.fields)
				end,
				interfaces = function()
					return rewireNamedTypes(config.interfaces)
				end,
			})
			return GraphQLObjectType.new(result)
		elseif isInterfaceType(object) then
			local config = object:toConfig()
			local result = Object.assign({}, config, {
				fields = function()
					return rewireFields(config.fields)
				end,
			})
			if Array.indexOf(Object.keys(result), "interfaces") ~= -1 then
				function result:interfaces()
					return rewireNamedTypes(config.interfaces)
				end
			end
			return GraphQLInterfaceType.new(result)
		elseif isUnionType(object) then
			local config = object:toConfig()
			local result = Object.assign({}, config, {
				types = function()
					return rewireNamedTypes(config.types)
				end,
			})
			return GraphQLUnionType.new(result)
		elseif isInputObjectType(object) then
			local config = object:toConfig()
			local result = Object.assign({}, config, {
				fields = function()
					return rewireInputFields(config.fields)
				end,
			})
			return GraphQLInputObjectType.new(result)
		elseif isEnumType(object) then
			local config = object:toConfig()
			return GraphQLEnumType.new(config)
		elseif isScalarType(object) then
			if isSpecifiedScalarType(object) then
				return object
			end
			local config = object:toConfig()

			local serialize = config.serialize
			local parseValue = config.parseValue
			local parseLiteral = config.parseLiteral

			if serialize then
				function config.serialize(...)
					return serialize(config, ...)
				end
			end
			if parseValue then
				function config.parseValue(...)
					return parseValue(config, ...)
				end
			end
			if parseLiteral then
				function config.parseLiteral(...)
					return parseLiteral(config, ...)
				end
			end

			return GraphQLScalarType.new(config)
		end
		error(Error.new(("Unexpected schema type: %s"):format(tostring(object))))
	end

	function rewireFields(fields)
		local map = Map.new()
		for _, field in fields do
			local entry = field[1]
			local field2 = fields:get(entry)
			local kind = rewireType(field2.type)
			if kind ~= nil and field2.args then
				field2.type = kind
				field2.args = rewireArgs(field2.args)
				map:set(entry, field2)
			end
		end
		return map
	end

	function rewireInputFields(fields)
		local map = Map.new()
		for _, field in fields do
			local entry = field[1]
			local field2 = fields:get(entry)
			local kind = rewireType(field2.type)
			if kind ~= nil then
				field2.type = kind
				map:set(entry, field2)
			end
		end
		return map
	end

	function rewireNamedTypes(items)
		local result = {}
		for _, item in items do
			local rewireType2 = rewireType(item)
			if rewireType2 ~= nil and rewireType2 ~= Object.None then
				table.insert(result, rewireType2)
			end
		end
		return result
	end

	function rewireType(node)
		if isListType(node) then
			local rewireType2 = rewireType(node.ofType)
			return if rewireType2 ~= nil and rewireType2 ~= Object.None then GraphQLList.new(rewireType2) else nil
		elseif isNonNullType(node) then
			local rewireType2 = rewireType(node.ofType)
			if rewireType2 ~= nil and rewireType2 ~= Object.None then
				return (GraphQLNonNull.new(rewireType2))
			end
			return nil
		elseif isNamedType(node) then
			local v = map:get(node.name)
			if v == nil then
				v = if isNamedStub(node) then getBuiltInForStub(node) else rewireNamedType(node)
				map:set(node.name, v)
				map2:set(v.name, (map:get(node.name)))
			end
			if v ~= nil and v ~= Object.None then
				return (map2:get(v.name))
			end
			return nil
		end
		return nil
	end

	map = Map.new()

	for _, item in items do
		local entry = item[1]

		map:set(entry, (items:get(entry)))
	end

	map2 = Map.new()

	for _, v in map do
		local entry = v[1]

		local result = map:get(entry)

		if result == nil or result == Object.None or String.startsWith(entry, "__") then
			continue
		end

		local name = result.name

		if String.startsWith(name, "__") then
			continue
		end

		if map2:get(name) ~= nil then
			console.warn(
				("Duplicate schema type name %s found; keeping the existing one found in the schema"):format(
					tostring(name)
				)
			)
		else
			map2:set(name, result)
		end
	end

	for _, v in map2 do
		local entry = v[1]

		map2:set(entry, rewireNamedType(map2:get(entry)))
	end

	local mapped = Array.map(p, function(object)
		return rewireDirective(object)
	end)
	return { typeMap = map2, directives = mapped }
end

return Rewire