-- 43 of 43 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent
local Packages = srcWorkspace.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array

local HttpService = game:GetService("HttpService")

local astImport = require(script.Parent.ast)

local visit = require(script.Parent.visitor).visit
local printBlockString = require(script.Parent.blockString).printBlockString

local printDocASTReducer

local join
local block
local wrap
local indent

local hasMultilineItems

local function print_(root)
	return visit(root, { leave = printDocASTReducer })
end

local function addDescription(cb)
	return function(_self, node)
		return join({ node.description, cb(node) }, "\n")
	end
end

printDocASTReducer = {
	Name = function(_, p)
		return p.value
	end,

	Variable = function(_, p): string
		return "$" .. tostring(p.name)
	end,

	Document = function(_self, node)
		return join(node.definitions, "\n\n") .. "\n"
	end,

	OperationDefinition = function(_self, node)
		local op = node.operation
		local name = node.name
		local varDefs = wrap("(", join(node.variableDefinitions, ", "), ")")
		local directives = join(node.directives, " ")
		local selectionSet = node.selectionSet

		if not name and (not directives or directives == "") and (not varDefs or varDefs == "") and op == "query" then
			return selectionSet
		end

		return join({ op, join({ name, varDefs }), directives, selectionSet }, " ")
	end,

	VariableDefinition = function(_self, node)
		local variable = node.variable
		local type_ = node.type
		local defaultValue = node.defaultValue
		local directives = node.directives
		return tostring(variable) .. ": " .. tostring(type_) .. wrap(" = ", defaultValue)
			.. wrap(" ", join(directives, " "))
	end,

	SelectionSet = function(_, value)
		return block(value.selections)
	end,

	Field = function(_self, node)
		local alias = node.alias
		local name = node.name
		local args = node.arguments
		local directives = node.directives
		local selectionSet = node.selectionSet
		local prefix = wrap("", alias, ": ") .. tostring(name)
		local argsLine = prefix .. wrap("(", join(args, ", "), ")")

		local argsLineLength = utf8.len(argsLine)
		assert(argsLineLength ~= nil, "invalid utf8 string")

		if argsLineLength > 80 then
			argsLine = prefix .. wrap("(\n", indent(join(args, "\n")), "\n)")
		end

		return join({ argsLine, join(directives, " "), selectionSet }, " ")
	end,

	Argument = function(_self, node): string
		local name = node.name
		local value = node.value
		return tostring(name) .. ": " .. tostring(value)
	end,

	FragmentSpread = function(_self, node)
		local name = node.name
		local directives = node.directives
		return "..." .. tostring(name) .. wrap(" ", join(directives, " "))
	end,

	InlineFragment = function(_self, node)
		local typeCondition = node.typeCondition
		local directives = node.directives
		local selectionSet = node.selectionSet

		return join({ "...", wrap("on ", typeCondition), join(directives, " "), selectionSet }, " ")
	end,

	FragmentDefinition = function(_self, node)
		local name = node.name
		local typeCondition = node.typeCondition
		local variableDefinitions = node.variableDefinitions
		local directives = node.directives
		local selectionSet = node.selectionSet

		return "fragment " .. tostring(name) .. wrap("(", join(variableDefinitions, ", "), ")") .. " "
			.. "on " .. tostring(typeCondition) .. " " .. wrap("", join(directives, " "), " ") .. tostring(selectionSet)
	end,

	IntValue = function(_, p)
		return p.value
	end,

	FloatValue = function(_, p)
		return p.value
	end,

	StringValue = function(_self, node, key: string)
		local value = node.value
		local isBlockingString = node.block

		if isBlockingString then
			return (printBlockString(value, key == "description" and "" or "  "))
		end
		return (HttpService:JSONEncode(value))
	end,
	BooleanValue = function(_self, node): string
		local value = node.value
		if value then
			return "true"
		end
		return "false"
	end,

	NullValue = function(_, _): string
		return "null"
	end,
	EnumValue = function(_, p)
		return p.value
	end,

	ListValue = function(_self, node)
		local values = node.values
		return "[" .. join(values, ", ") .. "]"
	end,
	ObjectValue = function(_self, node)
		local fields = node.fields
		return "{" .. join(fields, ", ") .. "}"
	end,
	ObjectField = function(_self, node)
		local name = node.name
		local value = node.value
		return name .. ": " .. value
	end,

	Directive = function(_self, node)
		local name = node.name
		local args = node.arguments
		return "@" .. tostring(name) .. wrap("(", join(args, ", "), ")")
	end,

	NamedType = function(_, p)
		return p.name
	end,

	ListType = function(_self, node): string
		local type_ = node.type
		return "[" .. tostring(type_) .. "]"
	end,
	NonNullType = function(_self, node): string
		local type_ = node.type
		return tostring(type_) .. "!"
	end,

	SchemaDefinition = addDescription(function(node)
		local directives = node.directives
		local operationTypes = node.operationTypes

		return join({ "schema", join(directives, " "), block(operationTypes) }, " ")
	end),

	OperationTypeDefinition = function(_self, node): string
		local operation = node.operation
		local type_ = node.type
		return tostring(operation) .. ": " .. tostring(type_)
	end,

	ScalarTypeDefinition = addDescription(function(node)
		local name = node.name
		local directives = node.directives

		return join({ "scalar", name, join(directives, " ") }, " ")
	end),

	ObjectTypeDefinition = addDescription(function(node)
		local name = node.name
		local interfaces = node.interfaces
		local directives = node.directives
		local fields = node.fields
		return join({
			"type",
			name,
			wrap("implements ", join(interfaces, " & ")),
			join(directives, " "),
			block(fields),
		}, " ")
	end),

	FieldDefinition = addDescription(function(node)
		local name = node.name
		local args = node.arguments
		local type_ = node.type
		local directives = node.directives
		return tostring(name)
			.. (if hasMultilineItems(args) then wrap("(\n", indent(join(args, "\n")), "\n)") else wrap("(", join(args, ", "), ")"))
			.. ": " .. tostring(type_) .. wrap(" ", join(directives, " "))
	end),

	InputValueDefinition = addDescription(function(node)
		local name = node.name
		local type_ = node.type
		local defaultValue = node.defaultValue
		local directives = node.directives
		return join({
			tostring(name) .. ": " .. tostring(type_),
			wrap("= ", defaultValue),
			join(directives, " "),
		}, " ")
	end),

	InterfaceTypeDefinition = addDescription(function(node)
		local name = node.name
		local interfaces = node.interfaces
		local directives = node.directives
		local fields = node.fields

		return join({
			"interface",
			name,
			wrap("implements ", join(interfaces, " & ")),
			join(directives, " "),
			block(fields),
		}, " ")
	end),

	UnionTypeDefinition = addDescription(function(node)
		local name = node.name
		local directives = node.directives
		local types = node.types

		return join({
			"union",
			name,
			join(directives, " "),
			if types and #types ~= 0 then "= " .. join(types, " | ") else "",
		}, " ")
	end),

	EnumTypeDefinition = addDescription(function(node)
		local name = node.name
		local directives = node.directives
		local values = node.values

		return join({
			"enum",
			name,
			join(directives, " "),
			block(values),
		}, " ")
	end),

	EnumValueDefinition = addDescription(function(node)
		local name = node.name
		local directives = node.directives

		return join({
			name,
			join(directives, " "),
		}, " ")
	end),

	InputObjectTypeDefinition = addDescription(function(node)
		local name = node.name
		local directives = node.directives
		local fields = node.fields

		return join({
			"input",
			name,
			join(directives, " "),
			block(fields),
		}, " ")
	end),

	DirectiveDefinition = addDescription(function(node)
		local name = node.name
		local args = node.arguments
		local repeatable = node.repeatable
		local locations = node.locations

		return "directive @" .. tostring(name)
			.. (if hasMultilineItems(args) then wrap("(\n", indent(join(args, "\n")), "\n)") else wrap("(", join(args, ", "), ")"))
			.. (repeatable and " repeatable" or "") .. " on " .. join(locations, " | ")
	end),

	SchemaExtension = function(_self, node)
		local directives = node.directives
		local operationTypes = node.operationTypes

		return join({
			"extend schema",
			join(directives, " "),
			block(operationTypes),
		}, " ")
	end,

	ScalarTypeExtension = function(_self, node)
		local name = node.name
		local directives = node.directives

		return join({
			"extend scalar",
			name,
			join(directives, " "),
		}, " ")
	end,

	ObjectTypeExtension = function(_self, node)
		local name = node.name
		local interfaces = node.interfaces
		local directives = node.directives
		local fields = node.fields

		return join({
			"extend type",
			name,
			wrap("implements ", join(interfaces, " & ")),
			join(directives, " "),
			block(fields),
		}, " ")
	end,

	InterfaceTypeExtension = function(_self, node)
		local name = node.name
		local interfaces = node.interfaces
		local directives = node.directives
		local fields = node.fields

		return join({
			"extend interface",
			name,
			wrap("implements ", join(interfaces, " & ")),
			join(directives, " "),
			block(fields),
		}, " ")
	end,

	UnionTypeExtension = function(_self, node)
		local name = node.name
		local directives = node.directives
		local types = node.types

		return join({
			"extend union",
			name,
			join(directives, " "),
			if types and #types ~= 0 then "= " .. join(types, " | ") else "",
		}, " ")
	end,

	EnumTypeExtension = function(_self, node)
		local name = node.name
		local directives = node.directives
		local values = node.values

		return join({
			"extend enum",
			name,
			join(directives, " "),
			block(values),
		}, " ")
	end,

	InputObjectTypeExtension = function(_self, node)
		local name = node.name
		local directives = node.directives
		local fields = node.fields

		return join({
			"extend input",
			name,
			join(directives, " "),
			block(fields),
		}, " ")
	end,
}

function join(maybeArray, separator: string?)
	separator = separator or ""
	if maybeArray then
		return Array.join(
			Array.filter(maybeArray, function(maybe)
				return tostring(maybe) and maybe ~= ""
			end),
			separator
		)
	end
	return ""
end

function block(array)
	return wrap("{\n", indent(join(array, "\n")), "\n}")
end

function wrap(start: string, maybeString, end_: string?): string
	end_ = end_ or ""
	if maybeString ~= nil and maybeString ~= "" then
		return start .. tostring(maybeString) .. tostring(end_)
	end
	return ""
end

function indent(str: string)
	local substr = str:gsub("\n", "\n  ")
	return wrap("  ", substr)
end

local function isMultiline(str: string): boolean
	return string.find(tostring(str), "\n") ~= nil
end

function hasMultilineItems(maybeArray)
	return maybeArray ~= nil and Array.some(maybeArray, isMultiline)
end

return { print = print_ }