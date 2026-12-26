-- 24 of 25 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local parent = script.Parent.Parent
local parent2 = parent.Parent

local LuauPolyfill = require(parent2.LuauPolyfill)
local Array = LuauPolyfill.Array

local Boolean = LuauPolyfill.Boolean

local inspect = require(script.Parent.Parent.jsutils.inspect).inspect
local invariant = require(script.Parent.Parent.jsutils.invariant).invariant

local print_ = require(script.Parent.Parent.language.printer).print
local printBlockString = require(script.Parent.Parent.language.blockString).printBlockString

local isIntrospectionType = require(script.Parent.Parent.type.introspection).isIntrospectionType
local GraphQLString = require(script.Parent.Parent.type.scalars).GraphQLString
local isSpecifiedScalarType = require(script.Parent.Parent.type.scalars).isSpecifiedScalarType
local typeDirectives = require(script.Parent.Parent.type.directives)

local DEFAULT_DEPRECATION_REASON = typeDirectives.DEFAULT_DEPRECATION_REASON
local isSpecifiedDirective = typeDirectives.isSpecifiedDirective
local definition = require(script.Parent.Parent.type.definition)
local isScalarType = definition.isScalarType
local isObjectType = definition.isObjectType
local isInterfaceType = definition.isInterfaceType
local isUnionType = definition.isUnionType
local isEnumType = definition.isEnumType
local isInputObjectType = definition.isInputObjectType

local schema2 = require(script.Parent.Parent.type.schema)

local ast = require(script.Parent.Parent.language.ast)

local astFromValue = require(script.Parent.astFromValue).astFromValue
local NULL = require(script.Parent.astFromValue).NULL
local luaUtilsIsNillish = require(script.Parent.Parent.luaUtils.isNillish)
local isNillish = luaUtilsIsNillish.isNillish
local isNotNillish = luaUtilsIsNillish.isNotNillish

local printScalar, printDescription, printFilteredSchema, isDefinedType
local printSchemaDefinition, printDirective, printType, isSchemaOfCommonNames, printObject
local printArgs, printInputValue, printDeprecated, printBlock, printInterface, printUnion
local printEnum, printInputObject, printSpecifiedByUrl
local printFields
local function printSchema(schema)
	return printFilteredSchema(schema, function(p)
		return not isSpecifiedDirective(p)
	end, isDefinedType)
end

local function printIntrospectionSchema(schema)
	return printFilteredSchema(schema, isSpecifiedDirective, isIntrospectionType)
end

function isDefinedType(type_): boolean
	return not isSpecifiedScalarType(type_) and not isIntrospectionType(type_)
end

function printFilteredSchema(schema, directiveFilter, typeFilter)
	local directives = Array.filter(schema:getDirectives(), directiveFilter)

	local types = Array.filter(schema:getTypeMap():values(), typeFilter)

	local combined = Array.concat(
		{ printSchemaDefinition(schema) },
		Array.map(directives, function(directive)
			return printDirective(directive)
		end),
		Array.map(types, function(kind)
			return printType(kind)
		end)
	)

	local filtered = Array.filter(combined, function(p)
		return Boolean.toJSBoolean(p)
	end)

	return Array.join(filtered, "\n\n") .. "\n"
end

function printSchemaDefinition(schema)
	if isNillish(schema.description) and isSchemaOfCommonNames(schema) then
		return
	end

	local operationTypes = {}
	local queryType = schema:getQueryType()

	if isNotNillish(queryType) then
		table.insert(operationTypes, ("  query: %s"):format(queryType.name))
	end

	local mutationType = schema:getMutationType()

	if isNotNillish(mutationType) then
		table.insert(
			operationTypes,
			("  mutation: %s"):format(mutationType.name)
		)
	end

	local subscriptionType = schema:getSubscriptionType()

	if isNotNillish(subscriptionType) then
		table.insert(
			operationTypes,
			("  subscription: %s"):format(subscriptionType.name)
		)
	end

	return printDescription(schema) .. ("schema {\n%s\n}"):format(Array.join(operationTypes, "\n"))
end

function isSchemaOfCommonNames(schema): boolean
	local queryType = schema:getQueryType()

	if isNotNillish(queryType) and queryType.name ~= "Query" then
		return false
	end

	local mutationType = schema:getMutationType()

	if isNotNillish(mutationType) and mutationType.name ~= "Mutation" then
		return false
	end

	local subscriptionType = schema:getSubscriptionType()

	if isNotNillish(subscriptionType) and subscriptionType.name ~= "Subscription" then
		return false
	end

	return true
end

function printType(type_)
	if isScalarType(type_) then
		return printScalar(type_)
	end
	if isObjectType(type_) then
		return printObject(type_)
	end
	if isInterfaceType(type_) then
		return printInterface(type_)
	end
	if isUnionType(type_) then
		return printUnion(type_)
	end
	if isEnumType(type_) then
		return printEnum(type_)
	end

	if isInputObjectType(type_) then
		return printInputObject(type_)
	end

	invariant(false, "Unexpected type: " .. inspect(type_))

	return ""
end

function printScalar(type_)
	return printDescription(type_) .. ("scalar %s"):format(type_.name) .. printSpecifiedByUrl(type_)
end

local function printImplementedInterfaces(type_)
	local interfaces = type_.getInterfaces(type_)

	if #interfaces > 0 then
		return " implements " .. Array.join(
			Array.map(interfaces, function(interface)
				return interface.name
			end),
			" & "
		)
	end
	return ""
end

function printObject(type_)
	return printDescription(type_) .. ("type %s"):format(type_.name) .. printImplementedInterfaces(type_)
		.. printFields(type_)
end

function printInterface(type_)
	return printDescription(type_) .. ("interface %s"):format(type_.name) .. printImplementedInterfaces(type_)
		.. printFields(type_)
end

function printUnion(type_)
	local types = type_:getTypes()
	local possibleTypes = if #types > 0 then " = " .. Array.join(types, " | ") else ""

	return printDescription(type_) .. "union " .. type_.name .. possibleTypes
end

function printEnum(type_)
	local values = Array.map(type_:getValues(), function(value, index)
		return printDescription(value, "  ", index == 1) .. "  " .. value.name
			.. printDeprecated(value.deprecationReason)
	end)

	return printDescription(type_) .. ("enum %s"):format(type_.name) .. printBlock(values)
end

function printInputObject(type_)
	local fields = Array.map(type_:getFields():values(), function(f, index)
		return printDescription(f, "  ", index == 1) .. "  " .. printInputValue(f)
	end)

	return printDescription(type_) .. ("input %s"):format(type_.name) .. printBlock(fields)
end

function printFields(type_)
	local fields = Array.map(
		type_.getFields(type_):values(),
		function(def, index)
			return printDescription(def, "  ", index == 1) .. "  " .. def.name .. printArgs(def.args, "  ") .. ": "
				.. tostring(def.type) .. printDeprecated(def.deprecationReason)
		end
	)

	return printBlock(fields)
end

function printBlock(items)
	return if #items ~= 0 then " {\n" .. Array.join(items, "\n") .. "\n}" else ""
end

function printArgs(args, indentation_: string?)
	local indentation = if indentation_ ~= nil then indentation_ else ""

	if #args == 0 then
		return ""
	end

	if Array.every(args, function(arg)
		return isNillish(arg.description)
	end) then
		return "(" .. Array.join(Array.map(args, printInputValue), ", ") .. ")"
	end

	return "(\n" .. Array.join(
		Array.map(args, function(arg, index)
			return printDescription(arg, "  " .. indentation, index == 1) .. "  " .. indentation .. printInputValue(arg)
		end),
		"\n"
	) .. "\n" .. indentation .. ")"
end

function printInputValue(arg)
	local defaultAST = astFromValue(arg.defaultValue, arg.type)
	local argDecl = arg.name .. ": " .. tostring(arg.type)

	if isNotNillish(defaultAST) then
		argDecl ..= (" = %s"):format(print_(defaultAST))
	end

	return argDecl .. printDeprecated(arg.deprecationReason)
end

function printDirective(directive)
	return printDescription(directive) .. "directive @" .. directive.name .. printArgs(directive.args)
		.. (directive.isRepeatable and " repeatable" or "") .. " on " .. Array.join(directive.locations, " | ")
end

function printDeprecated(reason: string?)
	if isNillish(reason) then
		return ""
	end

	local reasonAST = astFromValue(reason, GraphQLString)

	if reasonAST and reason ~= DEFAULT_DEPRECATION_REASON then
		return " @deprecated(reason: " .. print_(reasonAST) .. ")"
	end

	return " @deprecated"
end

function printSpecifiedByUrl(scalar)
	if isNillish(scalar.specifiedByUrl) then
		return ""
	end

	local url = scalar.specifiedByUrl
	local urlAST = astFromValue(url, GraphQLString)

	invariant(urlAST, "Unexpected null value returned from `astFromValue` for specifiedByUrl")

	return " @specifiedBy(url: " .. print_(urlAST) .. ")"
end

function printDescription(def, indentation_: string?, firstInBlock_: boolean?)
	local indentation = if indentation_ ~= nil then indentation_ else ""

	local firstInBlock = firstInBlock_ == nil or firstInBlock_

	local description = def.description

	if isNillish(description) then
		return ""
	end

	local blockString = printBlockString(description, "", string.len(description) > 70)
	local prefix
	if Boolean.toJSBoolean(indentation) and not firstInBlock then
		prefix = "\n" .. indentation
	else
		prefix = indentation
	end

	local replaced = string.gsub(blockString, "\n", "\n" .. indentation)
	return prefix .. replaced .. "\n"
end

return {
	printSchema = printSchema,
	printIntrospectionSchema = printIntrospectionSchema,
	printType = printType,
	NULL = NULL,
}