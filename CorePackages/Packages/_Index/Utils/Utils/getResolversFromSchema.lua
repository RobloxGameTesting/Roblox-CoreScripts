local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean

local GetResolversFromSchema = {}
local GraphQL = require(Package.GraphQL)
local GraphQLScalarType = GraphQL.GraphQLScalarType

local isScalarType = GraphQL.isScalarType
local isEnumType = GraphQL.isEnumType
local isInterfaceType = GraphQL.isInterfaceType
local isUnionType = GraphQL.isUnionType
local isObjectType = GraphQL.isObjectType
local isSpecifiedScalarType = GraphQL.isSpecifiedScalarType

local Interfaces = require(script.Parent.Interfaces)

local String = LuauPolyfill.String

function GetResolversFromSchema.getResolversFromSchema(object, flag: boolean?)
	local resolvers = {}

	local typeMap = object:getTypeMap()

	for _, kind in typeMap do
		local entry = kind[1]

		if String.startsWith(entry, "__") then
			continue
		end

		local result = typeMap:get(entry)

		if Boolean.toJSBoolean(isScalarType(result)) then
			if not Boolean.toJSBoolean(isSpecifiedScalarType(result)) then
				local config = result:toConfig()

				config.astNode = nil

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

				resolvers[tostring(entry)] = GraphQLScalarType.new(config)
			end
		elseif Boolean.toJSBoolean(isEnumType(result)) then
			resolvers[tostring(entry)] = {}

			local values = result:getValues()

			for _, value in values do
				resolvers[tostring(entry)][tostring(value.name)] = value.value
			end
		elseif Boolean.toJSBoolean(isInterfaceType(result)) or Boolean.toJSBoolean(isUnionType(result)) then
			if result.resolveType ~= nil then
				resolvers[entry] = { __resolveType = result.resolveType }
			end
		elseif Boolean.toJSBoolean(isObjectType(result)) then
			resolvers[tostring(entry)] = {}

			if result.isTypeOf ~= nil then
				resolvers[entry].__isTypeOf = result.isTypeOf
			end

			local fields = result:getFields()

			for _, field in fields do
				local entry2 = field[1]

				local field2 = fields:get(entry2)

				if field2.subscribe ~= nil then
					resolvers[tostring(entry)][tostring(entry2)] = Boolean.toJSBoolean(
						resolvers[tostring(entry)][tostring(entry2)]
					) and resolvers[tostring(entry)][tostring(entry2)] or {}
					resolvers[tostring(entry)][tostring(entry2)].subscribe = field2.subscribe
				end

				if
					field2.resolve == nil
					or (if typeof(field2.resolve) == "table" then field2.resolve.name else nil) == "defaultFieldResolver"
				then
					continue
				end

				local name = if typeof(field2.resolve) == "table" then field2.resolve.name else nil
				if name == "defaultMergedResolver" then
					if not Boolean.toJSBoolean(flag) then
						continue
					end
				elseif name == "defaultFieldResolver" then
					continue
				end
				resolvers[tostring(entry)][tostring(entry2)] = Boolean.toJSBoolean(
					resolvers[tostring(entry)][tostring(entry2)]
				) and resolvers[tostring(entry)][tostring(entry2)] or {}
				resolvers[tostring(entry)][tostring(entry2)].resolve = field2.resolve
			end
		end
	end

	return resolvers
end

return GetResolversFromSchema