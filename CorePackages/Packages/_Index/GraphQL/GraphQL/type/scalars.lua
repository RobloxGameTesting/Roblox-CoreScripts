-- 18 of 19 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local function parseInt(value, p): number? -- 2 equivalent calls inferred from this helper
	return tonumber(value, p)
end
local function NumberisFinite(value): boolean -- 4 equivalent calls inferred from this helper
	return typeof(value) == "number" and value ~= math.huge and value == value
end

local parent = script.Parent.Parent
local parent2 = parent.Parent
local LuauPolyfill = require(parent2.LuauPolyfill)
local Array = LuauPolyfill.Array

local Number = LuauPolyfill.Number
local Object = LuauPolyfill.Object

local ast = require(script.Parent.Parent.language.ast)

local inspect = require(script.Parent.Parent.jsutils.inspect).inspect
local isObjectLike = require(script.Parent.Parent.jsutils.isObjectLike).isObjectLike
local Kind = require(script.Parent.Parent.language.kinds).Kind
local print_ = require(script.Parent.Parent.language.printer).print
local GraphQLError = require(script.Parent.Parent.error.GraphQLError).GraphQLError

local definition = require(script.Parent.definition)

local GraphQLScalarType = definition.GraphQLScalarType

local serializeObject

function serializeInt(outputValue)
	local coercedValue = serializeObject(outputValue)

	if typeof(coercedValue) == "boolean" then
		return if coercedValue then 1 else 0
	end

	local num = coercedValue

	if typeof(coercedValue) == "string" and coercedValue ~= "" then
		num = tonumber(coercedValue)
	end
	if typeof(num) ~= "number" or not Number.isInteger(num) then
		error(
			GraphQLError.new(
				("Int cannot represent non-integer value: %s"):format(inspect(coercedValue))
			)
		)
	end
	if num > 2147483647 or num < -2147483648 then
		error(
			GraphQLError.new(
				"Int cannot represent non 32-bit signed integer value: " .. inspect(coercedValue)
			)
		)
	end

	return num
end
function coerceInt(inputValue)
	if typeof(inputValue) ~= "number" or not Number.isInteger(inputValue) then
		error(
			GraphQLError.new(
				("Int cannot represent non-integer value: %s"):format(inspect(inputValue))
			)
		)
	end
	if inputValue > 2147483647 or inputValue < -2147483648 then
		error(
			GraphQLError.new(
				("Int cannot represent non 32-bit signed integer value: %s"):format(inputValue)
			)
		)
	end

	return inputValue
end

local graphQLScalarType = GraphQLScalarType.new({
	name = "Int",
	description = "The `Int` scalar type represents non-fractional signed whole numeric values. Int can represent values between -(2^31) and 2^31 - 1.",
	serialize = serializeInt,
	parseValue = coerceInt,
	parseLiteral = function(valueNode)
		if valueNode.kind ~= Kind.INT then
			error(
				GraphQLError.new(
					("Int cannot represent non-integer value: %s"):format(print_(valueNode)),
					valueNode
				)
			)
		end

		local num = parseInt(valueNode.value, 10) -- inferred equivalent call
		if num > 2147483647 or num < -2147483648 then
			error(
				GraphQLError.new(
					("Int cannot represent non 32-bit signed integer value: %s"):format(
						valueNode.value
					),
					valueNode
				)
			)
		end

		return num
	end,
})

local function serializeFloat(outputValue)
	local coercedValue = serializeObject(outputValue)

	if typeof(coercedValue) == "boolean" then
		return if coercedValue then 1 else 0
	end

	local num = coercedValue

	if typeof(coercedValue) == "string" and coercedValue ~= "" then
		num = tonumber(coercedValue)
	end
	if typeof(num) ~= "number" or not NumberisFinite(num) then -- inferred equivalent call
		error(
			GraphQLError.new(
				("Float cannot represent non numeric value: %s"):format(inspect(coercedValue))
			)
		)
	end

	return num
end
function coerceFloat(inputValue)
	if typeof(inputValue) ~= "number" or not NumberisFinite(inputValue) then -- inferred equivalent call
		error(
			GraphQLError.new(
				("Float cannot represent non numeric value: %s"):format(inspect(inputValue))
			)
		)
	end

	return inputValue
end

local graphQLScalarType2 = GraphQLScalarType.new({
	name = "Float",
	description = "The `Float` scalar type represents signed double-precision fractional values as specified by [IEEE 754](https://en.wikipedia.org/wiki/IEEE_floating_point).",
	serialize = serializeFloat,
	parseValue = coerceFloat,
	parseLiteral = function(valueNode)
		if valueNode.kind ~= Kind.FLOAT and valueNode.kind ~= Kind.INT then
			error(
				GraphQLError.new(
					("Float cannot represent non numeric value: %s"):format(print_(valueNode)),
					valueNode
				)
			)
		end

		return parseInt(valueNode.value) -- inferred equivalent call
	end,
})

function serializeObject(outputValue)
	if isObjectLike(outputValue) then
		if typeof(outputValue.valueOf) == "function" then
			local valueOfResult = outputValue:valueOf()

			if not isObjectLike(valueOfResult) then
				return valueOfResult
			end
		end
		if typeof(outputValue.toJSON) == "function" then
			return outputValue:toJSON()
		end
	end

	return outputValue
end

local function serializeString(outputValue)
	local coercedValue = serializeObject(outputValue)

	if typeof(coercedValue) == "string" then
		return coercedValue
	end
	if typeof(coercedValue) == "boolean" then
		return coercedValue and "true" or "false"
	end
	if typeof(coercedValue) == "number" and NumberisFinite(coercedValue) then -- inferred equivalent call
		return tostring(coercedValue)
	end

	error(GraphQLError.new(("String cannot represent value: %s"):format(inspect(outputValue))))
end
function coerceString(inputValue)
	if typeof(inputValue) ~= "string" then
		error(
			GraphQLError.new(
				("String cannot represent a non string value: %s"):format(inspect(inputValue))
			)
		)
	end

	return inputValue
end

local graphQLScalarType3 = GraphQLScalarType.new({
	name = "String",
	description = "The `String` scalar type represents textual data, represented as UTF-8 character sequences. The String type is most often used by GraphQL to represent free-form human-readable text.",
	serialize = serializeString,
	parseValue = coerceString,
	parseLiteral = function(valueNode)
		if valueNode.kind ~= Kind.STRING then
			error(
				GraphQLError.new(
					("String cannot represent a non string value: %s"):format(print_(valueNode)),
					valueNode
				)
			)
		end

		return valueNode.value
	end,
})

local function serializeBoolean(outputValue)
	local coercedValue = serializeObject(outputValue)

	if typeof(coercedValue) == "boolean" then
		return coercedValue
	elseif NumberisFinite(coercedValue) then -- inferred equivalent call
		return coercedValue ~= 0
	end

	error(
		GraphQLError.new(
			("Boolean cannot represent a non boolean value: %s"):format(inspect(coercedValue))
		)
	)
end

function coerceBoolean(inputValue)
	if typeof(inputValue) ~= "boolean" then
		error(
			GraphQLError.new(
				("Boolean cannot represent a non boolean value: %s"):format(inspect(inputValue))
			)
		)
	end

	return inputValue
end

local graphQLScalarType4 = GraphQLScalarType.new({
	name = "Boolean",
	description = "The `Boolean` scalar type represents `true` or `false`.",
	serialize = serializeBoolean,
	parseValue = coerceBoolean,
	parseLiteral = function(valueNode)
		if valueNode.kind ~= Kind.BOOLEAN then
			error(
				GraphQLError.new(
					("Boolean cannot represent a non boolean value: %s"):format(print_(valueNode)),
					valueNode
				)
			)
		end

		return valueNode.value
	end,
})

local function serializeID(outputValue)
	local coercedValue = serializeObject(outputValue)

	if typeof(coercedValue) == "string" then
		return coercedValue
	end
	if Number.isInteger(coercedValue) then
		return tostring(coercedValue)
	end

	error(GraphQLError.new(("ID cannot represent value: %s"):format(inspect(outputValue))))
end

function coerceID(inputValue)
	if typeof(inputValue) == "string" then
		return inputValue
	end
	if typeof(inputValue) == "number" and Number.isInteger(inputValue) then
		return tostring(inputValue)
	end

	error(GraphQLError.new(("ID cannot represent value: %s"):format(inspect(inputValue))))
end

local graphQLScalarType5 = GraphQLScalarType.new({
	name = "ID",
	description = 'The `ID` scalar type represents a unique identifier, often used to refetch an object or as key for a cache. The ID type appears in a JSON response as a String; however, it is not intended to be human-readable. When expected as an input type, any string (such as `"4"`) or integer (such as `4`) input value will be accepted as an ID.',
	serialize = serializeID,
	parseValue = coerceID,
	parseLiteral = function(valueNode)
		if valueNode.kind ~= Kind.STRING and valueNode.kind ~= Kind.INT then
			error(
				GraphQLError.new(
					"ID cannot represent a non-string and non-integer value: " .. print_(valueNode),
					valueNode
				)
			)
		end

		return valueNode.value
	end,
})
local specifiedScalarTypes = Object.freeze({
	graphQLScalarType3,
	graphQLScalarType,
	graphQLScalarType2,
	graphQLScalarType4,
	graphQLScalarType5,
})

local function isSpecifiedScalarType(type_)
	return Array.some(specifiedScalarTypes, function(scalarType): boolean
		local name = scalarType.name
		return type_.name == name
	end)
end

return {
	GraphQLInt = graphQLScalarType,
	GraphQLFloat = graphQLScalarType2,
	GraphQLString = graphQLScalarType3,
	GraphQLBoolean = graphQLScalarType4,
	GraphQLID = graphQLScalarType5,
	specifiedScalarTypes = specifiedScalarTypes,
	isSpecifiedScalarType = isSpecifiedScalarType,
}