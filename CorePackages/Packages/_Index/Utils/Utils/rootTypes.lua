local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Error = LuauPolyfill.Error
local Map = LuauPolyfill.Map
local Set = LuauPolyfill.Set

local RootTypes = {}
local GraphQL = require(Package.GraphQL)

local memoize1 = require(script.Parent.memoize).memoize1

local getRootTypeMap
local getRootTypes

function RootTypes.getDefinedRootType(p, p2)
	local rootTypeMap = getRootTypeMap(p)
	local definedRootType = rootTypeMap:get(p2)
	if definedRootType == nil then
		error(Error.new(('Root type for operation "%s" not defined by the given schema.'):format(tostring(p2))))
	end

	return definedRootType
end

local function setToArray(rootTypes) -- 1 equivalent call inferred from this helper
	local list = {}
	rootTypes:forEach(function(p)
		table.insert(list, p)
	end)
	return list
end

local getRootTypeNames = memoize1(function(p)
	local rootTypes = getRootTypes(p)

	return Set.new(Array.map(Array.concat({}, setToArray(rootTypes)), function(p) -- inferred equivalent call
		return p.name
	end))
end)
RootTypes.getRootTypeNames = getRootTypeNames

getRootTypes = memoize1(function(p)
	local rootTypeMap = getRootTypeMap(p)
	return Set.new(rootTypeMap:values())
end)
RootTypes.getRootTypes = getRootTypes

getRootTypeMap = memoize1(function(object)
	local map = Map.new()
	local queryType = object:getQueryType()
	if Boolean.toJSBoolean(queryType) then
		map:set("query", queryType)
	end

	local mutationType = object:getMutationType()
	if Boolean.toJSBoolean(mutationType) then
		map:set("mutation", mutationType)
	end

	local subscriptionType = object:getSubscriptionType()
	if Boolean.toJSBoolean(subscriptionType) then
		map:set("subscription", subscriptionType)
	end

	return map
end)
RootTypes.getRootTypeMap = getRootTypeMap
return RootTypes