local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object

local MapSchema = {}
local GraphQL = require(Package.GraphQL)

local GraphQLObjectType = GraphQL.GraphQLObjectType

local GraphQLSchema = GraphQL.GraphQLSchema

local isInterfaceType = GraphQL.isInterfaceType
local isEnumType = GraphQL.isEnumType
local isObjectType = GraphQL.isObjectType
local isScalarType = GraphQL.isScalarType
local isUnionType = GraphQL.isUnionType
local isInputObjectType = GraphQL.isInputObjectType

local GraphQLInputObjectType = GraphQL.GraphQLInputObjectType

local GraphQLInterfaceType = GraphQL.GraphQLInterfaceType

local isLeafType = GraphQL.isLeafType
local isListType = GraphQL.isListType
local isNonNullType = GraphQL.isNonNullType
local isNamedType = GraphQL.isNamedType
local GraphQLList = GraphQL.GraphQLList
local GraphQLNonNull = GraphQL.GraphQLNonNull
local GraphQLEnumType = GraphQL.GraphQLEnumType

local Kind = GraphQL.Kind

local getObjectTypeFromTypeMap = require(script.Parent.getObjectTypeFromTypeMap).getObjectTypeFromTypeMap
local Interfaces = require(script.Parent.Interfaces)

local MapperKind = Interfaces.MapperKind

local rewireTypes = require(script.Parent.rewire).rewireTypes
local transformInputValue = require(script.Parent.transformInputValue)

local serializeInputValue = transformInputValue.serializeInputValue
local parseInputValue = transformInputValue.parseInputValue

local Map = LuauPolyfill.Map

local String = LuauPolyfill.String

local mapTypes

local mapArguments

local mapFields

local mapDefaultValues

local mapEnumValues

local getEnumValueMapper
local getDirectiveMapper
local mapDirectives

local getFieldMapper
local getTypeMapper
local getArgumentMapper
local getNewType
local correctASTNodes

function MapSchema.mapSchema(object, p)
	local v = if p ~= nil then p else {}
	local mappedArguments = mapArguments(
		mapFields(
			mapTypes(
				mapDefaultValues(
					mapEnumValues(
						mapTypes(
							mapDefaultValues(object:getTypeMap(), object, serializeInputValue),
							object,
							v,
							function(p)
								return isLeafType(p)
							end
						),
						object,
						v
					),
					object,
					parseInputValue
				),
				object,
				v,
				function(p)
					return not Boolean.toJSBoolean(isLeafType(p))
				end
			),
			object,
			v
		),
		object,
		v
	)
	local directives = object:getDirectives()
	local mappedDirectives = mapDirectives(directives, object, v)

	local rewireTypes2 = rewireTypes(mappedArguments, mappedDirectives)
	local typeMap, directives2 = rewireTypes2.typeMap, rewireTypes2.directives

	return GraphQLSchema.new(Object.assign({}, object:toConfig(), {
		query = getObjectTypeFromTypeMap(typeMap, getObjectTypeFromTypeMap(mappedArguments, object:getQueryType()))
			or Object.None,
		mutation = getObjectTypeFromTypeMap(
			typeMap,
			getObjectTypeFromTypeMap(mappedArguments, object:getMutationType())
		)
			or Object.None,

		subscription = getObjectTypeFromTypeMap(
			typeMap,
			getObjectTypeFromTypeMap(mappedArguments, object:getSubscriptionType())
		) or Object.None,
		types = typeMap:values() or Object.None,
		directives = directives2 or Object.None,
	}))
end

function mapTypes(items, object, p, fn)
	local fn2 = if fn ~= nil
		then fn
		else function(): boolean
			return true
		end

	local map = Map.new()
	for _, list in items do
		local v = table.unpack(list)
		if not String.startsWith(v, "__") then
			local result = items:get(v)
			if result == nil or result == Object.None or not fn2(result) then
				map:set(v, result)
			else
				local typeMapper = getTypeMapper(object, p, v)
				if typeMapper == nil or typeMapper == Object.None then
					map:set(v, result)
				else
					local result2 = typeMapper(result, object)

					if result2 == nil then
						map:set(v, result)
					else
						map:set(v, result2)
					end
				end
			end
		end
	end

	return map
end

function mapEnumValues(mappedTypes, object, p)
	local enumValueMapper = getEnumValueMapper(p)
	if not Boolean.toJSBoolean(enumValueMapper) then
		return mappedTypes
	end

	return mapTypes(
		mappedTypes,
		object,
		{
			[tostring(MapperKind.ENUM_TYPE)] = function(object2)
				local config = object2:toConfig()
				local values = config.values

				local map = Map.new()
				for _, list in values do
					local v = table.unpack(list)
					local result = values:get(v)

					local list2 = enumValueMapper(
						result,
						object2.name,
						object,
						v
					)

					if list2 == nil then
						map:set(v, result)
					elseif Boolean.toJSBoolean(Array.isArray(list2)) then
						local v2, v3 = table.unpack(list2, 1, 2)

						map:set(
							v2,
							if v3 == nil then result else v3
						)
					elseif list2 ~= Object.None then
						map:set(v, list2)
					end
				end

				return (correctASTNodes(
					GraphQLEnumType.new(Object.assign({}, config, { values = map }))
				))
			end,
		},
		function(p)
			return isEnumType(p)
		end
	)
end

function mapDefaultValues(p, object, inputValue)
	local mappedArguments = mapArguments(p, object, {
		[MapperKind.ARGUMENT] = function(p2)
			if p2.defaultValue == nil then
				return p2
			end
			local newType = getNewType(p, p2.type)
			if newType ~= nil then
				return Object.assign(
					{},
					p2,
					{ defaultValue = inputValue(newType, p2.defaultValue) }
				)
			end

			return nil
		end,
	})

	return mapFields(mappedArguments, object, {
		[MapperKind.INPUT_OBJECT_FIELD] = function(p)
			if p.defaultValue == nil then
				return p
			end
			local newType = getNewType(mappedArguments, p.type)
			if newType ~= nil then
				return Object.assign(
					{},
					p,
					{ defaultValue = inputValue(newType, p.defaultValue) }
				)
			end

			return nil
		end,
	})
end

function getNewType(object, kind)
	if Boolean.toJSBoolean(isListType(kind)) then
		local newType = getNewType(object, kind.ofType)

		if newType ~= nil then
			return (GraphQLList.new(newType))
		end
		return nil
	elseif Boolean.toJSBoolean(isNonNullType(kind)) then
		local newType = getNewType(object, kind.ofType)

		if newType ~= nil then
			return (GraphQLNonNull.new(newType))
		end
		return nil
	elseif Boolean.toJSBoolean(isNamedType(kind)) then
		local result = object:get(kind.name)

		if result ~= nil then
			return result
		end

		return nil
	end
	return nil
end

function mapFields(items, object, p)
	local map = Map.new()
	for _, list in items do
		local v = table.unpack(list)

		if String.startsWith(v, "__") then
			continue
		end

		local result = items:get(v)

		if
			not Boolean.toJSBoolean(isObjectType(result))
			and not Boolean.toJSBoolean(isInterfaceType(result))
			and not Boolean.toJSBoolean(isInputObjectType(result))
		then
			map:set(v, result)
		else
			local fieldMapper = getFieldMapper(object, p, v)
			if fieldMapper == nil or fieldMapper == Object.None then
				map:set(v, result)
			else
				local config = result:toConfig()

				local fields = config.fields

				local map2 = Map.new()
				for _, list2 in fields do
					local v2 = table.unpack(list2)

					local field = fields:get(v2)

					local list3 = fieldMapper(field, v2, v, object)

					if list3 == nil then
						map2:set(v2, field)
					elseif Boolean.toJSBoolean(Array.isArray(list3)) then
						local value, v3 = table.unpack(list3, 1, 2)

						if v3.astNode ~= nil and v3.astNode ~= Object.None then
							v3.astNode = Object.assign({}, v3.astNode, {
								name = Object.assign({}, v3.astNode.name, { value = value }),
							})
						end

						map2:set(
							value,
							if v3 == nil then field else v3
						)
					elseif list3 ~= Object.None then
						map2:set(v2, list3)
					end
				end

				if Boolean.toJSBoolean(isObjectType(result)) then
					map:set(
						v,
						(correctASTNodes(
							GraphQLObjectType.new(
								Object.assign(
									{},
									config,
									{ fields = map2 }
								)
							)
						))
					)
				elseif Boolean.toJSBoolean(isInterfaceType(result)) then
					map:set(
						v,
						(correctASTNodes(
							GraphQLInterfaceType.new(
								Object.assign(
									{},
									config,
									{ fields = map2 }
								)
							)
						))
					)
				else
					map:set(
						v,
						(correctASTNodes(
							GraphQLInputObjectType.new(Object.assign({}, config, { fields = map2 }))
						))
					)
				end
			end
		end
	end

	return map
end

function mapArguments(items, object, p)
	local map = Map.new()
	for _, list in items do
		local v = table.unpack(list)

		if String.startsWith(v, "__") then
			continue
		end

		local result = items:get(v)

		if not Boolean.toJSBoolean(isObjectType(result)) and not Boolean.toJSBoolean(isInterfaceType(result)) then
			map:set(v, result)
		else
			local argumentMapper = getArgumentMapper(p)
			if argumentMapper == nil or argumentMapper == Object.None then
				map:set(v, result)
			else
				local config = result:toConfig()

				local fields = config.fields

				local map2 = Map.new()

				for _, list2 in fields do
					local v2 = table.unpack(list2)
					local field = fields:get(v2)

					local args = field.args
					if args == nil or args == Object.None then
						map2:set(v2, field)
					else
						local keys = args:keys()

						if not (#keys > 0) then
							map2:set(v2, field)
						else
							local map3 = Map.new()

							for _, key in keys do
								local arg = args:get(key)

								local list3 = argumentMapper(arg, v2, v, object)

								if list3 == nil then
									map3:set(key, arg)
								elseif Boolean.toJSBoolean(Array.isArray(list3)) then
									local v3, v4 = table.unpack(list3, 1, 2)

									map3:set(v3, v4)
								elseif list3 ~= Object.None then
									map3:set(key, list3)
								end
							end

							map2:set(
								v2,
								Object.assign(
									{},
									field,
									{ args = map3 }
								)
							)
						end
					end
				end
				if Boolean.toJSBoolean(isObjectType(result)) then
					map:set(
						v,
						GraphQLObjectType.new(
							Object.assign(
								{},
								config,
								{ fields = map2 }
							)
						)
					)
				elseif Boolean.toJSBoolean(isInterfaceType(result)) then
					map:set(
						v,
						GraphQLInterfaceType.new(
							Object.assign(
								{},
								config,
								{ fields = map2 }
							)
						)
					)
				else
					map:set(
						v,
						GraphQLInputObjectType.new(
							Object.assign(
								{},
								config,
								{ fields = map2 }
							)
						)
					)
				end
			end
		end
	end

	return map
end

function mapDirectives(directives, object, p)
	local directiveMapper = getDirectiveMapper(p)
	if directiveMapper == nil or directiveMapper == Object.None then
		return Array.slice(directives)
	end

	local result = {}

	for _, directive in directives do
		local result2 = directiveMapper(directive, object)

		if result2 == nil then
			table.insert(result, directive)
		elseif result2 ~= Object.None then
			table.insert(result, result2)
		end
	end
	return result
end
local function getTypeSpecifiers(object, p: string)
	local kind = object:getType(p)

	local typeSpecifiers = { MapperKind.TYPE }

	if Boolean.toJSBoolean(isObjectType(kind)) then
		typeSpecifiers = Array.concat(typeSpecifiers, { MapperKind.COMPOSITE_TYPE, MapperKind.OBJECT_TYPE })

		if p == (if typeof(object:getQueryType()) == "table" then object:getQueryType().name else nil) then
			typeSpecifiers = Array.concat(typeSpecifiers, { MapperKind.ROOT_OBJECT, MapperKind.QUERY })
		elseif p == (if typeof(object:getMutationType()) == "table" then object:getMutationType().name else nil) then
			typeSpecifiers = Array.concat(typeSpecifiers, { MapperKind.ROOT_OBJECT, MapperKind.MUTATION })
		elseif p == (if typeof(object:getSubscriptionType()) == "table" then object:getSubscriptionType().name else nil) then
			typeSpecifiers = Array.concat(typeSpecifiers, { MapperKind.ROOT_OBJECT, MapperKind.SUBSCRIPTION })
		end
	elseif Boolean.toJSBoolean(isInputObjectType(kind)) then
		table.insert(typeSpecifiers, MapperKind.INPUT_OBJECT_TYPE)
	elseif Boolean.toJSBoolean(isInterfaceType(kind)) then
		typeSpecifiers = Array.concat(typeSpecifiers, {
			MapperKind.COMPOSITE_TYPE,
			MapperKind.ABSTRACT_TYPE,
			MapperKind.INTERFACE_TYPE,
		})
	elseif Boolean.toJSBoolean(isUnionType(kind)) then
		typeSpecifiers = Array.concat(typeSpecifiers, {
			MapperKind.COMPOSITE_TYPE,
			MapperKind.ABSTRACT_TYPE,
			MapperKind.UNION_TYPE,
		})
	elseif Boolean.toJSBoolean(isEnumType(kind)) then
		table.insert(typeSpecifiers, MapperKind.ENUM_TYPE)
	elseif Boolean.toJSBoolean(isScalarType(kind)) then
		table.insert(typeSpecifiers, MapperKind.SCALAR_TYPE)
	end
	return typeSpecifiers
end

function getTypeMapper(object, dict, p: string)
	local typeSpecifiers = getTypeSpecifiers(object, p)
	local entry

	local list = Array.concat({}, typeSpecifiers)

	while not Boolean.toJSBoolean(entry) and #list > 0 do
		local v = table.remove(list)
		entry = dict[tostring(v)]
	end
	if entry ~= nil then
		return entry
	end
	return nil
end
local function getFieldSpecifiers(object, p: string)
	local kind = object:getType(p)

	local fieldSpecifiers = { MapperKind.FIELD }

	if Boolean.toJSBoolean(isObjectType(kind)) then
		fieldSpecifiers = Array.concat(fieldSpecifiers, { MapperKind.COMPOSITE_FIELD, MapperKind.OBJECT_FIELD })

		if p == (if typeof(object:getQueryType()) == "table" then object:getQueryType().name else nil) then
			fieldSpecifiers = Array.concat(fieldSpecifiers, { MapperKind.ROOT_FIELD, MapperKind.QUERY_ROOT_FIELD })
		elseif p == (if typeof(object:getMutationType()) == "table" then object:getMutationType().name else nil) then
			fieldSpecifiers = Array.concat(fieldSpecifiers, { MapperKind.ROOT_FIELD, MapperKind.MUTATION_ROOT_FIELD })
		elseif p == (if typeof(object:getSubscriptionType()) == "table" then object:getSubscriptionType().name else nil) then
			fieldSpecifiers = Array.concat(fieldSpecifiers, {
				MapperKind.ROOT_FIELD,
				MapperKind.SUBSCRIPTION_ROOT_FIELD,
			})
		end
	elseif Boolean.toJSBoolean(isInterfaceType(kind)) then
		fieldSpecifiers = Array.concat(fieldSpecifiers, { MapperKind.COMPOSITE_FIELD, MapperKind.INTERFACE_FIELD })
	elseif Boolean.toJSBoolean(isInputObjectType(kind)) then
		table.insert(fieldSpecifiers, MapperKind.INPUT_OBJECT_FIELD)
	end
	return fieldSpecifiers
end

function getFieldMapper(object, dict, p: string)
	local fieldSpecifiers = getFieldSpecifiers(object, p)
	local entry

	local list = Array.concat({}, table.unpack(fieldSpecifiers))

	while not Boolean.toJSBoolean(entry) and #list > 0 do
		local v = table.remove(list)
		entry = dict[tostring(v)]
	end
	return if entry ~= nil then entry else nil
end

function getArgumentMapper(dict)
	local entry = dict[tostring(MapperKind.ARGUMENT)]
	if entry ~= nil then
		return entry
	end
	return nil
end

function getDirectiveMapper(dict)
	local entry = dict[tostring(MapperKind.DIRECTIVE)]
	if entry ~= nil then
		return entry
	end
	return nil
end

function getEnumValueMapper(dict)
	local entry = dict[tostring(MapperKind.ENUM_VALUE)]
	if entry ~= nil then
		return entry
	end
	return nil
end

function correctASTNodes(kind)
	if Boolean.toJSBoolean(isObjectType(kind)) then
		local config = kind:toConfig()

		if config.astNode ~= nil then
			local fields = {}

			for _, list in config.fields do
				local v = table.unpack(list)

				local field = config.fields:get(v)

				if field.astNode ~= nil then
					table.insert(fields, field.astNode)
				end
			end

			config.astNode = Object.assign({}, config.astNode, { kind = Kind.OBJECT_TYPE_DEFINITION, fields = fields })
		end

		if config.extensionASTNodes ~= nil then
			config.extensionASTNodes = Array.map(config.extensionASTNodes, function(extensionASTNode)
				return Object.assign({}, extensionASTNode, { kind = Kind.OBJECT_TYPE_EXTENSION, fields = Object.None })
			end)
		end
		return GraphQLObjectType.new(config)
	elseif Boolean.toJSBoolean(isInterfaceType(kind)) then
		local config = kind:toConfig()

		if config.astNode ~= nil then
			local fields = {}

			for _, list in config.fields do
				local v = table.unpack(list)
				local field = config.fields:get(v)

				if field.astNode ~= nil then
					table.insert(fields, field.astNode)
				end
			end
			config.astNode = Object.assign(
				{},
				config.astNode,
				{ kind = Kind.INTERFACE_TYPE_DEFINITION, fields = fields }
			)
		end

		if config.extensionASTNodes ~= nil then
			config.extensionASTNodes = Array.map(config.extensionASTNodes, function(extensionASTNode)
				return Object.assign({}, extensionASTNode, {
					kind = Kind.INTERFACE_TYPE_EXTENSION,
					fields = Object.None,
				})
			end)
		end
		return GraphQLInterfaceType.new(config)
	elseif Boolean.toJSBoolean(isInputObjectType(kind)) then
		local config = kind:toConfig()

		if config.astNode ~= nil then
			local fields = {}

			for _, list in config.fields do
				local v = table.unpack(list)
				local field = config.fields:get(v)

				if field.astNode ~= nil then
					table.insert(fields, field.astNode)
				end
			end
			config.astNode = Object.assign(
				{},
				config.astNode,
				{ kind = Kind.INPUT_OBJECT_TYPE_DEFINITION, fields = fields }
			)
		end

		if config.extensionASTNodes ~= nil then
			config.extensionASTNodes = Array.map(config.extensionASTNodes, function(extensionASTNode)
				return Object.assign({}, extensionASTNode, {
					kind = Kind.INPUT_OBJECT_TYPE_EXTENSION,
					fields = Object.None,
				})
			end)
		end
		return GraphQLInputObjectType.new(config)
	elseif Boolean.toJSBoolean(isEnumType(kind)) then
		local config = kind:toConfig()

		if config.astNode ~= nil then
			local values = {}

			for _, list in config.values do
				local v = table.unpack(list)
				local value = config.values:get(v)

				if value.astNode ~= nil then
					table.insert(values, value.astNode)
				end
			end

			config.astNode = Object.assign({}, config.astNode, { values = values })
		end

		if config.extensionASTNodes ~= nil then
			config.extensionASTNodes = Array.map(config.extensionASTNodes, function(extensionASTNode)
				return Object.assign({}, extensionASTNode, { values = Object.None })
			end)
		end
		return GraphQLEnumType.new(config)
	end
	return kind
end

MapSchema.correctASTNodes = correctASTNodes
return MapSchema