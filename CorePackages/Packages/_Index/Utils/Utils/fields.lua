local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object
local Fields = {}
local GraphQL = require(Package.GraphQL)

local GraphQLObjectType = GraphQL.GraphQLObjectType

local MapperKind = require(script.Parent.Interfaces).MapperKind
local mapSchema = require(script.Parent.mapSchema)

local mapSchema2 = mapSchema.mapSchema
local correctASTNodes = mapSchema.correctASTNodes

local addTypes = require(script.Parent.addTypes).addTypes

local Map = LuauPolyfill.Map

function Fields.appendObjectFields(object, name: string, fields)
	if object:getType(name) == nil then
		return addTypes(object, { GraphQLObjectType.new({ name = name, fields = fields }) })
	end
	return mapSchema2(object, {
		[MapperKind.OBJECT_TYPE] = function(object)
			if object.name == name then
				local config = object:toConfig()
				local configFields = config.fields

				local map = Map.new()

				for _, field in configFields do
					local entry = field[1]

					map:set(entry, configFields:get(entry))
				end

				for _, field in fields do
					local entry = field[1]

					map:set(entry, fields:get(entry))
				end

				return (correctASTNodes(
					GraphQLObjectType.new(Object.assign({}, config, { fields = map }))
				))
			end

			return nil
		end,
	})
end

function Fields.removeObjectFields(p, name: string, callback)
	local map = Map.new()

	local mappedSchema = mapSchema2(p, {
		[MapperKind.OBJECT_TYPE] = function(object)
			if object.name == name then
				local config = object:toConfig()
				local fields = config.fields

				local map2 = Map.new()

				for _, list in fields do
					local v = table.unpack(list)

					local field = fields:get(v)

					if Boolean.toJSBoolean(callback(v, field)) then
						map:set(v, field)
					else
						map2:set(v, field)
					end
				end

				return (correctASTNodes(
					GraphQLObjectType.new(Object.assign({}, config, { fields = map2 }))
				))
			end

			return nil
		end,
	})

	return { mappedSchema, map }
end

function Fields.selectObjectFields(p, name: string, callback)
	local map = Map.new()

	mapSchema2(p, {
		[tostring(MapperKind.OBJECT_TYPE)] = function(object)
			if object.name == name then
				local config = object:toConfig()
				local fields = config.fields

				for _, field in fields do
					local entry = field[1]

					local field2 = fields:get(entry)

					if Boolean.toJSBoolean(callback(entry, field2)) then
						map:set(entry, field2)
					end
				end
			end

			return nil
		end,
	})

	return map
end

function Fields.modifyObjectFields(p, name: string, callback, items)
	local map = Map.new()

	local mappedSchema = mapSchema2(p, {
		[MapperKind.OBJECT_TYPE] = function(object)
			if object.name == name then
				local config = object:toConfig()
				local fields = config.fields

				local map2 = Map.new()

				for _, field in fields do
					local entry = field[1]

					local field2 = fields:get(entry)

					if Boolean.toJSBoolean(callback(entry, field2)) then
						map:set(entry, field2)
					else
						map2:set(entry, field2)
					end
				end

				for _, item in items do
					local entry = item[1]

					local result = items:get(entry)
					map2:set(entry, result)
				end

				return (correctASTNodes(
					GraphQLObjectType.new(Object.assign({}, config, { fields = map2 }))
				))
			end

			return nil
		end,
	})

	return { mappedSchema, map }
end

return Fields