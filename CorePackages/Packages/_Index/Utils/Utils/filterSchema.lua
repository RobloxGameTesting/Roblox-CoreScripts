local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object
local FilterSchema = {}
local GraphQL = require(Package.GraphQL)

local GraphQLInputObjectType = GraphQL.GraphQLInputObjectType
local GraphQLInterfaceType = GraphQL.GraphQLInterfaceType
local GraphQLObjectType = GraphQL.GraphQLObjectType

local Interfaces = require(script.Parent.Interfaces)

local MapperKind = Interfaces.MapperKind

local mapSchema = require(script.Parent.mapSchema).mapSchema
local types = require(script.Parent.types)

local filterRootFields
local filterElementFields

function FilterSchema.filterSchema(data)
	local schema = data.schema

	local fn = if data.typeFilter == nil
		then function(...): boolean
			return true
		end
		else data.typeFilter

	local fieldFilter = if data.fieldFilter ~= nil then data.fieldFilter else nil
	local rootFieldFilter = if data.rootFieldFilter ~= nil then data.rootFieldFilter else nil
	local objectFieldFilter = if data.objectFieldFilter ~= nil then data.objectFieldFilter else nil
	local interfaceFieldFilter = if data.interfaceFieldFilter ~= nil then data.interfaceFieldFilter else nil
	local inputObjectFieldFilter = if data.inputObjectFieldFilter ~= nil then data.inputObjectFieldFilter else nil
	local argumentFilter = if data.argumentFilter ~= nil then data.argumentFilter else nil

	local mappedSchema = mapSchema(schema, {
		[MapperKind.QUERY] = function(object)
			return filterRootFields(object, "Query", rootFieldFilter, argumentFilter)
		end,

		[MapperKind.MUTATION] = function(object)
			return filterRootFields(object, "Mutation", rootFieldFilter, argumentFilter)
		end,

		[MapperKind.SUBSCRIPTION] = function(object)
			return filterRootFields(object, "Subscription", rootFieldFilter, argumentFilter)
		end,

		[MapperKind.OBJECT_TYPE] = function(object)
			if Boolean.toJSBoolean(fn(object.name, object)) then
				return (filterElementFields(
					GraphQLObjectType,
					object,
					Boolean.toJSBoolean(objectFieldFilter) and objectFieldFilter or fieldFilter,
					argumentFilter
				))
			end
			return Object.None
		end,

		[MapperKind.INTERFACE_TYPE] = function(object)
			if Boolean.toJSBoolean(fn(object.name, object)) then
				return (filterElementFields(
					GraphQLInterfaceType,
					object,
					Boolean.toJSBoolean(interfaceFieldFilter) and interfaceFieldFilter or fieldFilter,
					argumentFilter
				))
			end
			return Object.None
		end,

		[MapperKind.INPUT_OBJECT_TYPE] = function(object)
			if Boolean.toJSBoolean(fn(object.name, object)) then
				return (filterElementFields(
					GraphQLInputObjectType,
					object,
					Boolean.toJSBoolean(inputObjectFieldFilter) and inputObjectFieldFilter or fieldFilter
				))
			end
			return Object.None
		end,

		[MapperKind.UNION_TYPE] = function(p)
			return if Boolean.toJSBoolean(fn(p.name, p)) then nil else Object.None
		end,

		[MapperKind.ENUM_TYPE] = function(p)
			return if Boolean.toJSBoolean(fn(p.name, p)) then nil else Object.None
		end,

		[MapperKind.SCALAR_TYPE] = function(p)
			return if Boolean.toJSBoolean(fn(p.name, p)) then nil else Object.None
		end,
	})

	return mappedSchema
end

function filterRootFields(object, p: string, rootFieldFilter, argumentFilter)
	if Boolean.toJSBoolean(Boolean.toJSBoolean(rootFieldFilter) and rootFieldFilter or argumentFilter) then
		local config = object:toConfig()

		for _, list in config.fields do
			local v = table.unpack(list)
			local field = config.fields:get(v)

			if rootFieldFilter and not rootFieldFilter(
				p,
				v,
				(config.fields:get(v))
			) then
				config.fields:delete(v)
			elseif Boolean.toJSBoolean(if Boolean.toJSBoolean(argumentFilter) then field.args else argumentFilter) then
				for _, list2 in field.args do
					local v2 = table.unpack(list2)

					if not argumentFilter(p, v, v2, field.args:get(v2)) then
						field.args:delete(v2)
					end
				end
			end
		end

		return GraphQLObjectType.new(config)
	end
	return object
end

function filterElementFields(kind, object, fieldFilter, callback)
	if Boolean.toJSBoolean(Boolean.toJSBoolean(fieldFilter) and fieldFilter or callback) then
		local config = object:toConfig()

		for _, list in config.fields do
			local v = table.unpack(list)
			local field = config.fields:get(v)

			if Boolean.toJSBoolean(
				fieldFilter and not fieldFilter(object.name, v, config.fields:get(v))
			) then
				config.fields:delete(v)
			elseif Boolean.toJSBoolean(
				if Boolean.toJSBoolean(callback) then Array.indexOf(Object.keys(field), "args") ~= -1 else callback
			) then
				for _, list2 in field.args do
					local v2 = table.unpack(list2)

					if not Boolean.toJSBoolean(callback(object.name, v, v2, field.args:get(v2))) then
						field.args:delete(v2)
					end
				end
			end
		end

		return kind.new(config)
	end

	return nil
end

return FilterSchema