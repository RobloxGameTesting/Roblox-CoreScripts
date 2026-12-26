local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object

local AddTypes = {}

local GraphQL = require(Package.GraphQL)
local GraphQLSchema = GraphQL.GraphQLSchema

local isNamedType = GraphQL.isNamedType
local isDirective = GraphQL.isDirective

local getObjectTypeFromTypeMap = require(script.Parent.getObjectTypeFromTypeMap).getObjectTypeFromTypeMap
local rewireTypes = require(script.Parent.rewire).rewireTypes

local Map = LuauPolyfill.Map

function AddTypes.addTypes(object, items)
	local config = object:toConfig()

	local map = Map.new()
	for _, kind in config.types do
		map:set(kind.name, kind)
	end

	local items2 = {}

	for _, directive in config.directives do
		items2[tostring(directive.name)] = directive
	end
	for _, item in items do
		if Boolean.toJSBoolean(isNamedType(item)) then
			map:set(item.name, item)
		elseif Boolean.toJSBoolean(isDirective(item)) then
			items2[item.name] = item
		end
	end

	local rewireTypes2 = rewireTypes(map, (Object.values(items2)))
	local typeMap, directives = rewireTypes2.typeMap, rewireTypes2.directives

	return GraphQLSchema.new(Object.assign({}, config, {
		query = getObjectTypeFromTypeMap(typeMap, object:getQueryType()),
		mutation = getObjectTypeFromTypeMap(typeMap, object:getMutationType()),
		subscription = getObjectTypeFromTypeMap(typeMap, object:getSubscriptionType()),

		types = typeMap:values(),

		directives = directives,
	}))
end

return AddTypes