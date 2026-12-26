local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Error = LuauPolyfill.Error

local console = LuauPolyfill.console

local Heal = {}
local GraphQL = require(Package.GraphQL)

local GraphQLList = GraphQL.GraphQLList

local GraphQLNonNull = GraphQL.GraphQLNonNull

local isNamedType = GraphQL.isNamedType

local isObjectType = GraphQL.isObjectType
local isInterfaceType = GraphQL.isInterfaceType
local isUnionType = GraphQL.isUnionType
local isInputObjectType = GraphQL.isInputObjectType
local isLeafType = GraphQL.isLeafType
local isListType = GraphQL.isListType
local isNonNullType = GraphQL.isNonNullType

local Map = LuauPolyfill.Map
local String = LuauPolyfill.String

local healTypes

function Heal.healSchema(object)
	healTypes(object:getTypeMap(), object:getDirectives())

	return object
end

function healTypes(typeMap, directives)
	local healFields
	local healInterfaces
	local healInputFields
	local healUnderlyingTypes
	local healType

	local function healNamedType(object)
		if Boolean.toJSBoolean(isObjectType(object)) then
			healFields(object)
			healInterfaces(object)

			return
		elseif Boolean.toJSBoolean(isInterfaceType(object)) then
			healFields(object)

			if object.getInterfaces ~= nil then
				healInterfaces(object)
			end

			return
		elseif Boolean.toJSBoolean(isUnionType(object)) then
			healUnderlyingTypes(object)

			return
		elseif Boolean.toJSBoolean(isInputObjectType(object)) then
			healInputFields(object)

			return
		elseif Boolean.toJSBoolean(isLeafType(object)) then
			return
		end

		error(Error.new(("Unexpected schema type: %s"):format(tostring(object))))
	end

	function healFields(object)
		local fields = object:getFields()

		for _, entry in fields:entries() do
			local entry2 = entry[1]
			local entry3 = entry[2]

			Array.filter(
				Array.map(entry3.args, function(arg)
					arg.type = healType(arg.type)
					return if arg.type ~= nil then arg else nil
				end),
				Boolean.toJSBoolean
			)

			entry3.type = healType(entry3.type)
			if entry3.type == nil then
				fields[tostring(entry2)] = nil
			end
		end
	end

	function healInterfaces(object)
		if object.getInterfaces ~= nil then
			local interfaces = object:getInterfaces()

			Array.concat(
				interfaces,
				Array.filter(
					Array.map(Array.splice(interfaces, 1), function(node)
						return (healType(node))
					end),
					Boolean.toJSBoolean
				)
			)
		end
	end

	function healInputFields(object)
		local fields = object:getFields()

		for _, entry in fields:entries() do
			local entry2 = entry[1]
			local entry3 = entry[2]

			entry3.type = healType(entry3.type)
			if entry3.type == nil then
				fields[tostring(entry2)] = nil
			end
		end
	end

	function healUnderlyingTypes(object)
		local types = object:getTypes()

		Array.concat(
			types,
			Array.filter(
				Array.map(Array.splice(types, 1), function(node)
					return (healType(node))
				end),
				Boolean.toJSBoolean
			)
		)
	end

	function healType(node)
		if Boolean.toJSBoolean(isListType(node)) then
			local healType2 = healType(node.ofType)

			if healType2 ~= nil then
				return (GraphQLList.new(healType2))
			end
			return nil
		elseif Boolean.toJSBoolean(isNonNullType(node)) then
			local healType2 = healType(node.ofType)

			if healType2 ~= nil then
				return (GraphQLNonNull.new(healType2))
			end
			return nil
		elseif Boolean.toJSBoolean(isNamedType(node)) then
			local result = typeMap:get(node.name)

			if Boolean.toJSBoolean(if Boolean.toJSBoolean(result) then node ~= result else result) then
				return result
			end
		end

		return node
	end

	local map = Map.new()

	for _, list in typeMap do
		local v = table.unpack(list)
		local result = typeMap:get(v)
		if result == nil or String.startsWith(v, "__") then
			continue
		end

		local name = result.name
		if String.startsWith(name, "__") then
			continue
		end
		if map:get(name) ~= nil then
			console.warn(
				("Duplicate schema type name %s found; keeping the existing one found in the schema"):format(name)
			)
		else
			map:set(name, result)
		end
	end

	for _, list in map do
		local v = table.unpack(list)
		local result = map:get(v)
		typeMap:set(v, result)
	end

	for _, directive in directives do
		directive.args = Array.filter(directive.args, function(arg): boolean
			arg.type = healType(arg.type)
			return arg.type ~= nil
		end)
	end

	for _, list in typeMap do
		local v = table.unpack(list)
		local object = typeMap:get(v)

		if not String.startsWith(v, "__") and Array.indexOf(map:keys(), v) ~= -1 and object ~= nil then
			healNamedType(object)
		end
	end

	for _, list in typeMap do
		local v = table.unpack(list)
		if not String.startsWith(v, "__") and Array.indexOf(map:keys(), v) == -1 then
			typeMap:set(v, nil)
		end
	end
end
Heal.healTypes = healTypes
return Heal