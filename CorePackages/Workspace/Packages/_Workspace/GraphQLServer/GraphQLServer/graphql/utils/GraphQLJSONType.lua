local parent = script:FindFirstAncestor("GraphQLServer").Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Error = LuauPolyfill.Error
local GraphQLJSONType = {}
local GraphQL = require(parent.GraphQL)
local GraphQLScalarType = GraphQL.GraphQLScalarType

local Kind = GraphQL.Kind
local Print = GraphQL.print

local parseLiteral

local function parseFloat(value, p): number? -- 1 equivalent call inferred from this helper
	return tonumber(value, p)
end

local function identity(p)
	return p
end

local function ensureObject(p)
	if Boolean.toJSBoolean(typeof(p) ~= "table" or p == nil or Array.isArray(p)) then
		error(Error.new(("JSONObject cannot represent non-object value: %s"):format(tostring(p))))
	end
	return p
end

local function parseObject(p, p2, p3) -- 2 equivalent calls inferred from this helper
	local literals = {}
	Array.forEach(p2.fields, function(field)
		literals[field.name.value] = parseLiteral(p, field.value, p3)
	end)
	return literals
end

function parseLiteral(p, data, dict)
	local kind = data.kind
	if kind == Kind.STRING or kind == Kind.BOOLEAN then
		return data.value
	elseif kind == Kind.INT or kind == Kind.FLOAT then
		return parseFloat(data.value) -- inferred equivalent call
	elseif kind == Kind.OBJECT then
		return parseObject(p, data, dict) -- inferred equivalent call
	elseif kind == Kind.LIST then
		return Array.map(data.values, function(value)
			return parseLiteral(p, value, dict)
		end)
	elseif kind == Kind.NULL then
		return nil
	elseif kind == Kind.VARIABLE then
		return if Boolean.toJSBoolean(dict) then dict[data.name.value] else nil
	end
	error(Error.new(("%s cannot represent value: %s"):format(p, Print(data))))
	return nil
end

local graphQLScalarType = GraphQLScalarType.new({
	name = "JSON",
	description = "The `JSON` scalar type represents JSON values as specified by [ECMA-404](http://www.ecma-international.org/publications/files/ECMA-ST/ECMA-404.pdf).",
	specifiedByUrl = "http://www.ecma-international.org/publications/files/ECMA-ST/ECMA-404.pdf",
	serialize = identity,
	parseValue = identity,
	parseLiteral = function(data, p)
		return parseLiteral("JSON", data, p)
	end,
})
GraphQLJSONType.GraphQLJSON = graphQLScalarType
GraphQLJSONType.default = graphQLScalarType

local graphQLScalarType2 = GraphQLScalarType.new({
	name = "JSONObject",
	description = "The `JSONObject` scalar type represents JSON objects as specified by [ECMA-404](http://www.ecma-international.org/publications/files/ECMA-ST/ECMA-404.pdf).",
	specifiedByUrl = "http://www.ecma-international.org/publications/files/ECMA-ST/ECMA-404.pdf",
	serialize = ensureObject,
	parseValue = ensureObject,
	parseLiteral = function(p, p2)
		if p.kind ~= Kind.OBJECT then
			error(Error.new(("JSONObject cannot represent non-object value: %s"):format(Print(p))))
		end

		return parseObject("JSONObject", p, p2) -- inferred equivalent call
	end,
})

GraphQLJSONType.GraphQLJSONObject = graphQLScalarType2

return GraphQLJSONType