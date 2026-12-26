local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object

local Comments = {}

local types = require(script.Parent.types)

local GraphQL = require(Package.GraphQL)

local visit = GraphQL.visit

local TokenKind = GraphQL.TokenKind

local GraphQL2 = require(Package.GraphQL)

local pushComment
local isFieldDefinitionNode
local getComment
local getLeadingCommentBlock
local dedentBlockStringValue
local getBlockStringIndentation
local isBlank
local leadingWhitespace

local String = LuauPolyfill.String

local dict = {}
function Comments.resetComments()
	dict = {}
end

function Comments.collectComment(data)
	local value = if typeof(data.name) == "table" then data.name.value else nil
	if value == nil then
		return
	end

	pushComment(data, value)

	local kind = data.kind
	if kind == "EnumTypeDefinition" then
		if Boolean.toJSBoolean(data.values) then
			for _, value2 in data.values do
				pushComment(value2, value, value2.name.value)
			end
		end
	elseif
		(kind == "ObjectTypeDefinition" or kind == "InputObjectTypeDefinition" or kind == "InterfaceTypeDefinition")
		and Boolean.toJSBoolean(data.fields)
	then
		for _, field in data.fields do
			pushComment(field, value, field.name.value)

			local toJSBoolean = Boolean.toJSBoolean
			local fieldDefinitionNode = isFieldDefinitionNode(field)
			if not toJSBoolean(
				if Boolean.toJSBoolean(fieldDefinitionNode) then field.arguments else fieldDefinitionNode
			) then
				continue
			end

			for _, argument in field.arguments do
				pushComment(argument, value, field.name.value, argument.name.value)
			end
		end
	end
end

function pushComment(p, value: string, p2: string?, p3: string?)
	local comment = getComment(p)

	if typeof(comment) ~= "string" or #comment == 0 then
		return
	end
	local list = { value }
	if Boolean.toJSBoolean(p2) then
		table.insert(list, p2)

		if Boolean.toJSBoolean(p3) then
			table.insert(list, p3)
		end
	end

	local joined = Array.join(list, ".")
	if not Boolean.toJSBoolean(dict[tostring(joined)]) then
		dict[tostring(joined)] = {}
	end

	table.insert(dict[joined], comment)
end
Comments.pushComment = pushComment
local function printComment(text: string): string
	local text2 = text:gsub("\n", "\n# ")
	return "\n# " .. text2
end

Comments.printComment = printComment

local function join(p, p2: string?)
	if Boolean.toJSBoolean(p) then
		return (Array.join(
			Array.filter(p, function(p)
				return Boolean.toJSBoolean(p)
			end),
			Boolean.toJSBoolean(p2) and p2 or ""
		))
	end
	return ""
end

local function hasMultilineItems(arguments) -- 2 equivalent calls inferred from this helper
	local some = if typeof(arguments) == "table"
		then Array.some(arguments, function(argument)
			return String.includes(argument, "\n")
		end)
		else nil

	return some ~= nil and some
end

local function addDescription(leave) -- 1 equivalent call inferred from this helper
	return function(p, p2, p3: string, p4, p5, list)
		local list2 = {}

		local reduced = Array.reduce(p5, function(p, key)
			if
				key ~= Object.None
				and Array.includes({ "fields", "arguments", "values" }, key)
				and Boolean.toJSBoolean(p.name)
			then
				table.insert(list2, p.name.value)
			end
			return if p == Object.None then key else p[key]
		end, list[1] or Object.None)

		local joined = Array.join(
			Array.filter(
				Array.concat({}, list2, {
					if typeof(if typeof(reduced) == "table" then reduced.name else nil) == "table" then (if typeof(reduced) == "table" then reduced.name else nil).value else nil,
				}),
				Boolean.toJSBoolean
			),
			"."
		)
		local v = {}

		if String.includes(p2.kind, "Definition") and Boolean.toJSBoolean(dict[joined]) then
			v = Array.concat(v, dict[joined])
		end

		return join(
			Array.concat(
				{},
				Array.map(v, printComment),
				{ p2.description or "", (leave(p, p2, p3, p4, p5, list)) }
			),
			"\n"
		)
	end
end
local function indent(text: string?): string? -- 4 equivalent calls inferred from this helper
	if Boolean.toJSBoolean(text) then
		local text2 = text:gsub("\n", "\n  ")
		return ("  %s"):format(text2)
	end
	return text
end

local function block(list): string -- 11 equivalent calls inferred from this helper
	return if list and #list ~= 0 then ("{\n%s\n}"):format(indent(join(list, "\n"))) else ""
end

local function wrap(p: string, p2, p3: string?) -- 23 equivalent calls inferred from this helper
	if Boolean.toJSBoolean(p2) then
		return p .. tostring(p2) .. (Boolean.toJSBoolean(p3) and p3 or "")
	end

	return ""
end

local function printBlockString(text: string, flag: boolean?): string
	local v = flag ~= nil and flag

	local text2 = text:gsub('"', '\\"""')
	if (text:sub(1, 1) == " " or text:sub(1, 1) == "\t") and String.indexOf(text, "\n") == -1 then
		local text3 = text2:gsub('"$', '"\n')
		return ('"""%s"""'):format(text3)
	end
	return ('"""\n%s\n"""'):format(if Boolean.toJSBoolean(v) then text2 else indent(text2)) -- inferred equivalent call
end

local dict2 = {
	Name = {
		leave = function(_, p)
			return p.value
		end,
	},
	Variable = {
		leave = function(_, p): string
			return "$" .. tostring(p.name)
		end,
	},

	Document = {
		leave = function(_, p)
			return join(p.definitions, "\n\n")
		end,
	},
	OperationDefinition = {
		leave = function(_, data): string
			local wrapped = wrap("(", join(data.variableDefinitions, ", "), ")") -- inferred equivalent call
			local joined = join({ data.operation, join({ data.name, wrapped }), join(data.directives, " ") }, " ")
			return tostring(joined) .. " " .. tostring(data.selectionSet)
		end,
	},
	VariableDefinition = {
		leave = function(_, node): string
			local variable = node.variable
			local kind = node.type
			local defaultValue = node.defaultValue
			local directives = node.directives
			return tostring(variable) .. ": " .. tostring(kind) .. tostring(wrap(" = ", defaultValue)) -- inferred equivalent call
				.. tostring(wrap(" ", join(directives, " "))) -- inferred equivalent call
		end,
	},
	SelectionSet = {
		leave = function(_, p)
			return block(p.selections) -- inferred equivalent call
		end,
	},

	Field = {
		leave = function(_, data)
			local alias = data.alias
			local name = data.name
			local arguments = data.arguments
			local directives = data.directives
			local selectionSet = data.selectionSet

			local text = wrap("", alias, ": ") .. name -- inferred equivalent call
			local text2 = text .. wrap("(", join(arguments, ", "), ")") -- inferred equivalent call

			if text2.length > 80 then
				text2 = text .. wrap("(\n", indent(join(arguments, "\n")), "\n)") -- inferred equivalent call
			end

			return join({ text2, join(directives, " "), selectionSet }, " ")
		end,
	},
	Argument = {
		leave = function(_, p): string
			local name, value = p.name, p.value
			return tostring(name) .. ": " .. tostring(value)
		end,
	},

	FragmentSpread = {
		leave = function(_, p): string
			local name, directives = p.name, p.directives
			return "..." .. tostring(name) .. tostring(wrap(" ", join(directives, " "))) -- inferred equivalent call
		end,
	},
	InlineFragment = {
		leave = function(_, data)
			local typeCondition = data.typeCondition
			local directives = data.directives
			local selectionSet = data.selectionSet
			return join({ "...", wrap("on ", typeCondition), join(directives, " "), selectionSet }, " ") -- inferred equivalent call
		end,
	},
	FragmentDefinition = {
		leave = function(_, data): string
			local name = data.name
			local typeCondition = data.typeCondition
			local variableDefinitions = data.variableDefinitions
			local directives = data.directives
			local selectionSet = data.selectionSet

			return ("fragment %s%s "):format(tostring(name), wrap("(", join(variableDefinitions, ", "), ")")) -- inferred equivalent call
				.. ("on %s %s"):format(tostring(typeCondition), tostring(wrap("", join(directives, " "), " "))) -- inferred equivalent call
				.. tostring(selectionSet)
		end,
	},

	IntValue = {
		leave = function(_, p)
			return p.value
		end,
	},

	FloatValue = {
		leave = function(_, p)
			return p.value
		end,
	},

	StringValue = {
		leave = function(_, p)
			local value, block2 = p.value, p.block
			if Boolean.toJSBoolean(block2) then
				return printBlockString(value)
			end

			local text = value:gsub("'", "\\'")
			return "'" .. text .. "'"
		end,
	},

	BooleanValue = {
		leave = function(_, p)
			local value = p.value
			return Boolean.toJSBoolean(value) and "true" or "false"
		end,
	},
	NullValue = {
		leave = function(): string
			return "null"
		end,
	},
	EnumValue = {
		leave = function(_, p)
			return p.value
		end,
	},

	ListValue = {
		leave = function(_, p): string
			local values = p.values
			return "[" .. tostring(join(values, ", ")) .. "]"
		end,
	},
	ObjectValue = {
		leave = function(_, p): string
			local fields = p.fields
			return "{" .. tostring(join(fields, ", ")) .. "}"
		end,
	},
	ObjectField = {
		leave = function(_, p): string
			local name, value = p.name, p.value
			return tostring(name) .. ": " .. tostring(value)
		end,
	},

	Directive = {
		leave = function(_, p): string
			local name, arguments = p.name, p.arguments
			return "@" .. tostring(name) .. tostring(wrap("(", join(arguments, ", "), ")")) -- inferred equivalent call
		end,
	},

	NamedType = {
		leave = function(_, p)
			return p.name
		end,
	},

	ListType = {
		leave = function(_, p): string
			local kind = p.type
			return "[" .. tostring(kind) .. "]"
		end,
	},
	NonNullType = {
		leave = function(_, p): string
			local kind = p.type
			return tostring(kind) .. "!"
		end,
	},

	SchemaDefinition = {
		leave = function(_, p)
			local directives, operationTypes = p.directives, p.operationTypes
			return join({ "schema", join(directives, " "), block(operationTypes) }, " ") -- inferred equivalent call
		end,
	},
	OperationTypeDefinition = {
		leave = function(_, p): string
			local operation, kind = p.operation, p.type
			return tostring(operation) .. ": " .. tostring(kind)
		end,
	},
	ScalarTypeDefinition = {
		leave = function(_, p)
			local name, directives = p.name, p.directives
			return join({ "scalar", name, join(directives, " ") }, " ")
		end,
	},
	ObjectTypeDefinition = {
		leave = function(_, data)
			local name = data.name
			local interfaces = data.interfaces
			local directives = data.directives
			local fields = data.fields
			return join({
				"type",
				name,
				wrap("implements ", join(interfaces, " & ")), -- inferred equivalent call
				join(directives, " "),
				block(fields), -- inferred equivalent call
			}, " ")
		end,
	},
	FieldDefinition = {
		leave = function(_, data)
			local name = data.name
			local arguments = data.arguments
			local kind = data.type
			local directives = data.directives

			return tostring(name)
				.. (if hasMultilineItems(arguments) then wrap("(\n", indent(join(arguments, "\n")), "\n)") else wrap("(", join(arguments, ", "), ")")) -- inferred equivalent call
				.. ": " .. tostring(kind) .. wrap(" ", join(directives, " ")) -- inferred equivalent call
		end,
	},

	InputValueDefinition = {
		leave = function(_, data)
			local name = data.name
			local kind = data.type
			local defaultValue = data.defaultValue
			local directives = data.directives
			return join({
				tostring(name) .. ": " .. tostring(kind),
				wrap("= ", defaultValue), -- inferred equivalent call
				join(directives, " "),
			}, " ")
		end,
	},
	InterfaceTypeDefinition = {
		leave = function(_, data)
			local name = data.name
			local interfaces = data.interfaces
			local directives = data.directives
			local fields = data.fields
			return join({
				"interface",
				name,
				wrap("implements ", join(interfaces, " & ")), -- inferred equivalent call
				join(directives, " "),
				block(fields), -- inferred equivalent call
			}, " ")
		end,
	},
	UnionTypeDefinition = {
		leave = function(_, node)
			local name, directives, types = node.name, node.directives, node.types
			return join({ "union", name, join(directives, " "), wrap("= ", join(types, " | ")) }, " ") -- inferred equivalent call
		end,
	},
	EnumTypeDefinition = {
		leave = function(_, data)
			local name, directives, values = data.name, data.directives, data.values
			return join({ "enum", name, join(directives, " "), block(values) }, " ") -- inferred equivalent call
		end,
	},
	EnumValueDefinition = {
		leave = function(_, p)
			local name, directives = p.name, p.directives
			return join({ name, join(directives, " ") }, " ")
		end,
	},
	InputObjectTypeDefinition = {
		leave = function(_, data)
			local name, directives, fields = data.name, data.directives, data.fields
			return join({ "input", name, join(directives, " "), block(fields) }, " ") -- inferred equivalent call
		end,
	},
	DirectiveDefinition = {
		leave = function(_, data)
			local name = data.name
			local arguments = data.arguments
			local repeatable = data.repeatable
			local locations = data.locations

			return "directive @" .. tostring(name)
				.. tostring(if Boolean.toJSBoolean(hasMultilineItems(arguments)) then wrap("(\n", indent(join(arguments, "\n")), "\n)") else wrap("(", join(arguments, ", "), ")")) -- inferred equivalent call
				.. (Boolean.toJSBoolean(repeatable) and " repeatable" or "") .. " on "
				.. tostring(join(locations, " | "))
		end,
	},
	SchemaExtension = {
		leave = function(_, p)
			local directives, operationTypes = p.directives, p.operationTypes
			return join({ "extend schema", join(directives, " "), block(operationTypes) }, " ") -- inferred equivalent call
		end,
	},
	ScalarTypeExtension = {
		leave = function(_, p)
			local name, directives = p.name, p.directives
			return join({ "extend scalar", name, join(directives, " ") }, " ")
		end,
	},
	ObjectTypeExtension = {
		leave = function(_, data)
			local name = data.name
			local interfaces = data.interfaces
			local directives = data.directives
			local fields = data.fields
			return join({
				"extend type",
				name,
				wrap("implements ", join(interfaces, " & ")), -- inferred equivalent call
				join(directives, " "),
				block(fields), -- inferred equivalent call
			}, " ")
		end,
	},
	InterfaceTypeExtension = {
		leave = function(_, data)
			local name = data.name
			local interfaces = data.interfaces
			local directives = data.directives
			local fields = data.fields
			return join({
				"extend interface",
				name,
				wrap("implements ", join(interfaces, " & ")), -- inferred equivalent call
				join(directives, " "),
				block(fields), -- inferred equivalent call
			}, " ")
		end,
	},
	UnionTypeExtension = {
		leave = function(_, node)
			local name, directives, types = node.name, node.directives, node.types
			return join({ "extend union", name, join(directives, " "), wrap("= ", join(types, " | ")) }, " ") -- inferred equivalent call
		end,
	},
	EnumTypeExtension = {
		leave = function(_, data)
			local name, directives, values = data.name, data.directives, data.values
			return join({ "extend enum", name, join(directives, " "), block(values) }, " ") -- inferred equivalent call
		end,
	},
	InputObjectTypeExtension = {
		leave = function(_, data)
			local name, directives, fields = data.name, data.directives, data.fields
			return join({ "extend input", name, join(directives, " "), block(fields) }, " ") -- inferred equivalent call
		end,
	},
}

local reduced = Array.reduce(
	Object.keys(dict2),
	function(p, key)
		return (Object.assign({}, p, {
			[key] = {
				leave = addDescription(dict2[key].leave), -- inferred equivalent call
			},
		}))
	end,
	{}
)

function Comments.printWithComments(root)
	return (visit(root, reduced))
end

function isFieldDefinitionNode(field): boolean
	return field.kind == "FieldDefinition"
end
function Comments.getDescription(p, p2)
	if p.description ~= nil then
		return p.description.value
	end
	if Boolean.toJSBoolean(if typeof(p2) == "table" then p2.commentDescriptions else nil) then
		return getComment(p)
	end

	return nil
end

function getComment(p)
	local leadingCommentBlock = getLeadingCommentBlock(p)
	if leadingCommentBlock ~= nil then
		return dedentBlockStringValue(("\n%s"):format(tostring(leadingCommentBlock)))
	end

	return nil
end

Comments.getComment = getComment

function getLeadingCommentBlock(p)
	local loc = p.loc
	if not Boolean.toJSBoolean(loc) then
		return
	end
	local list = {}

	local prev = loc.startToken.prev

	while
		prev ~= nil
		and prev.kind == TokenKind.COMMENT
		and prev.next ~= nil
		and prev.prev ~= nil
		and prev.line + 1 == prev.next.line
		and prev.line ~= prev.prev.line
	do
		local value = tostring(prev.value)

		table.insert(list, value)
		prev = prev.prev
	end

	return if #list > 0 then Array.join(Array.reverse(list), "\n") else nil
end

Comments.getLeadingCommentBlock = getLeadingCommentBlock

function dedentBlockStringValue(text: string)
	local parts = String.split(text, { "\r\n", "\n", "\r" })

	local blockStringIndentation = getBlockStringIndentation(parts)
	if blockStringIndentation ~= 0 then
		local i = 2

		while i <= #parts do
			parts[i] = String.slice(parts[i], blockStringIndentation + 1)

			i += 1
		end
	end

	while #parts > 0 and isBlank(parts[1]) do
		table.remove(parts, 1)
	end

	while #parts > 0 and isBlank(parts[#parts]) do
		table.remove(parts)
	end
	return Array.join(parts, "\n")
end
Comments.dedentBlockStringValue = dedentBlockStringValue

function getBlockStringIndentation(parts)
	local minCount

	local i = 2

	while i <= #parts do
		local part = parts[i]

		local count = leadingWhitespace(part)

		if count ~= #part then
			if minCount == nil or count < minCount then
				minCount = count
				if minCount == 0 then
					break
				end
			end
		end
		i += 1
	end

	return if minCount == nil then 0 else minCount
end
Comments.getBlockStringIndentation = getBlockStringIndentation

function leadingWhitespace(text: string)
	local count = 0

	while count < #text and (text:sub(count + 1, count + 1) == " " or text:sub(count + 1, count + 1) == "\t") do
		count += 1
	end
	return count
end

function isBlank(text: string): boolean
	return leadingWhitespace(text) == #text
end

return Comments