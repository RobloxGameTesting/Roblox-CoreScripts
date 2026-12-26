-- 73 of 74 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local LuauPolyfill = require(parent3.LuauPolyfill)

local err = require(parent2.error)

local tokenKind = require(parent.tokenKind)

local ast = require(parent.ast)
local Location = ast.Location

local source2 = require(parent.source)
local Source = source2.Source

local lexer = require(parent.lexer)
local Lexer = lexer.Lexer

local isPunctuatorTokenKind = lexer.isPunctuatorTokenKind

local TokenKind = tokenKind.TokenKind
local DirectiveLocation = require(parent.directiveLocation).DirectiveLocation
local Kind = require(parent.kinds).Kind

local syntaxError = require(script.Parent.Parent.error.syntaxError).syntaxError

local getTokenDesc
local getTokenKindDesc

local Parser = ({})
Parser.__index = Parser

local function parse(source, options)
	local parser = Parser.new(source, options)
	return parser:parseDocument()
end

local function parseValue(source, options)
	local parser = Parser.new(source, options)
	parser:expectToken(TokenKind.SOF)
	local value = parser:parseValueLiteral(false)
	parser:expectToken(TokenKind.EOF)
	return value
end

local function parseType(source, options)
	local parser = Parser.new(source, options)
	parser:expectToken(TokenKind.SOF)
	local type_ = parser:parseTypeReference()
	parser:expectToken(TokenKind.EOF)
	return type_
end

function Parser.new(source, options)
	local sourceObj = if typeof(source) == "string" then Source.new(source) else source

	local self = {}
	self._lexer = Lexer.new(sourceObj)
	self._options = options

	return setmetatable(self, Parser)
end

function Parser:parseName()
	local token = self:expectToken(TokenKind.NAME)
	return {
		kind = Kind.NAME,
		value = token.value,
		loc = self:loc(token),
	}
end

function Parser:parseDocument()
	local start = self._lexer.token
	return {
		kind = Kind.DOCUMENT,
		definitions = self:many(TokenKind.SOF, self.parseDefinition, TokenKind.EOF),
		loc = self:loc(start),
	}
end

function Parser:parseDefinition()
	if self:peek(TokenKind.NAME) then
		local tokenValue = self._lexer.token.value
		if tokenValue == "query" or tokenValue == "mutation" or tokenValue == "subscription" then
			return self:parseOperationDefinition()
		elseif tokenValue == "fragment" then
			return self:parseFragmentDefinition()
		elseif
			tokenValue == "schema"
			or tokenValue == "scalar"
			or tokenValue == "type"
			or tokenValue == "interface"
			or tokenValue == "union"
			or tokenValue == "enum"
			or tokenValue == "input"
			or tokenValue == "directive"
		then
			return self:parseTypeSystemDefinition()
		elseif tokenValue == "extend" then
			return self:parseTypeSystemExtension()
		end
	elseif self:peek(TokenKind.BRACE_L) then
		return self:parseOperationDefinition()
	elseif self:peekDescription() then
		return self:parseTypeSystemDefinition()
	end

	error(self:unexpected())
end

function Parser:parseOperationDefinition()
	local start = self._lexer.token
	if self:peek(TokenKind.BRACE_L) then
		return {
			kind = Kind.OPERATION_DEFINITION,
			operation = "query",
			name = nil,
			variableDefinitions = {},
			directives = {},
			selectionSet = self:parseSelectionSet(),
			loc = self:loc(start),
		}
	end

	local operation = self:parseOperationType()
	local name
	if self:peek(TokenKind.NAME) then
		name = self:parseName()
	end
	return {
		kind = Kind.OPERATION_DEFINITION,
		operation = operation,
		name = name,
		variableDefinitions = self:parseVariableDefinitions(),
		directives = self:parseDirectives(false),
		selectionSet = self:parseSelectionSet(),
		loc = self:loc(start),
	}
end

function Parser:parseOperationType()
	local operationToken = self:expectToken(TokenKind.NAME)

	if operationToken.value == "query" then
		return "query"
	elseif operationToken.value == "mutation" then
		return "mutation"
	elseif operationToken.value == "subscription" then
		return "subscription"
	end

	error(self:unexpected(operationToken))
end

function Parser:parseVariableDefinitions()
	return self:optionalMany(TokenKind.PAREN_L, self.parseVariableDefinition, TokenKind.PAREN_R)
end

function Parser:parseVariableDefinition()
	local start = self._lexer.token
	local _ref0 = self:parseVariable()
	self:expectToken(TokenKind.COLON)
	local _ref1 = self:parseTypeReference()
	return {
		kind = Kind.VARIABLE_DEFINITION,
		variable = _ref0,
		type = _ref1,
		defaultValue = if self:expectOptionalToken(TokenKind.EQUALS) then self:parseValueLiteral(true) else nil,

		directives = self:parseDirectives(true),
		loc = self:loc(start),
	}
end

function Parser:parseVariable()
	local start = self._lexer.token
	self:expectToken(TokenKind.DOLLAR)
	return {
		kind = Kind.VARIABLE,
		name = self:parseName(),
		loc = self:loc(start),
	}
end

function Parser:parseSelectionSet()
	local start = self._lexer.token
	return {
		kind = Kind.SELECTION_SET,
		selections = self:many(TokenKind.BRACE_L, self.parseSelection, TokenKind.BRACE_R),
		loc = self:loc(start),
	}
end

function Parser:parseSelection()
	if self:peek(TokenKind.SPREAD) then
		return self:parseFragment()
	end
	return self:parseField()
end

function Parser:parseField()
	local start = self._lexer.token

	local nameOrAlias = self:parseName()
	local alias

	local name

	if self:expectOptionalToken(TokenKind.COLON) then
		alias = nameOrAlias
		name = self:parseName()
	else
		name = nameOrAlias
	end

	return {
		kind = Kind.FIELD,
		alias = alias,
		name = name,
		arguments = self:parseArguments(false),
		directives = self:parseDirectives(false),
		selectionSet = self:peek(TokenKind.BRACE_L) and self:parseSelectionSet() or nil,
		loc = self:loc(start),
	}
end

function Parser:parseArguments(isConst: boolean)
	local item = if isConst then self.parseConstArgument else self.parseArgument

	return self:optionalMany(TokenKind.PAREN_L, item, TokenKind.PAREN_R)
end

function Parser:parseArgument()
	local start = self._lexer.token
	local name = self:parseName()

	self:expectToken(TokenKind.COLON)
	return {
		kind = Kind.ARGUMENT,
		name = name,
		value = self:parseValueLiteral(false),
		loc = self:loc(start),
	}
end

function Parser:parseConstArgument()
	local start = self._lexer.token
	local _ref0 = self:parseName()
	self:expectToken(TokenKind.COLON)
	local _ref1 = self:parseValueLiteral(true)
	return {
		kind = Kind.ARGUMENT,
		name = _ref0,
		value = _ref1,
		loc = self:loc(start),
	}
end

function Parser:parseFragment()
	local start = self._lexer.token
	self:expectToken(TokenKind.SPREAD)

	local hasTypeCondition = self:expectOptionalKeyword("on")
	if not hasTypeCondition and self:peek(TokenKind.NAME) then
		return {
			kind = Kind.FRAGMENT_SPREAD,
			name = self:parseFragmentName(),
			directives = self:parseDirectives(false),
			loc = self:loc(start),
		}
	end
	return {
		kind = Kind.INLINE_FRAGMENT,
		typeCondition = if hasTypeCondition then self:parseNamedType() else nil,
		directives = self:parseDirectives(false),
		selectionSet = self:parseSelectionSet(),
		loc = self:loc(start),
	}
end

function Parser:parseFragmentDefinition()
	local start = self._lexer.token
	self:expectKeyword("fragment")

	if (self._options and self._options.experimentalFragmentVariables) == true then
		local name = self:parseFragmentName()
		local variableDefinitions = self:parseVariableDefinitions()
		self:expectKeyword("on")
		local typeConditions = self:parseNamedType()
		local directives = self:parseDirectives(false)
		local selectionSet = self:parseSelectionSet()
		local loc = self:loc(start)
		return {
			kind = Kind.FRAGMENT_DEFINITION,
			name = name,
			variableDefinitions = variableDefinitions,
			typeCondition = typeConditions,
			directives = directives,
			selectionSet = selectionSet,
			loc = loc,
		}
	end
	local name = self:parseFragmentName()
	self:expectKeyword("on")
	local typeCondition = self:parseNamedType()
	local directives = self:parseDirectives(false)
	local selectionSet = self:parseSelectionSet()
	local loc = self:loc(start)
	return {
		kind = Kind.FRAGMENT_DEFINITION,
		name = name,
		typeCondition = typeCondition,
		directives = directives,
		selectionSet = selectionSet,
		loc = loc,
	}
end

function Parser:parseFragmentName()
	if self._lexer.token.value == "on" then
		error(self:unexpected())
	end
	return self:parseName()
end

function Parser:parseValueLiteral(isConst: boolean)
	local token = self._lexer.token

	local kind = token.kind
	if kind == TokenKind.BRACKET_L then
		return self:parseList(isConst)
	elseif kind == TokenKind.BRACE_L then
		return self:parseObject(isConst)
	elseif kind == TokenKind.INT then
		self._lexer:advance()
		return {
			kind = Kind.INT,
			value = token.value,
			loc = self:loc(token),
		}
	elseif kind == TokenKind.FLOAT then
		self._lexer:advance()
		return {
			kind = Kind.FLOAT,
			value = token.value,
			loc = self:loc(token),
		}
	elseif kind == TokenKind.STRING or kind == TokenKind.BLOCK_STRING then
		return self:parseStringLiteral()
	elseif kind == TokenKind.NAME then
		self._lexer:advance()
		local tokenValue = token.value
		if tokenValue == "true" then
			return { kind = Kind.BOOLEAN, value = true, loc = self:loc(token) }
		elseif tokenValue == "false" then
			return { kind = Kind.BOOLEAN, value = false, loc = self:loc(token) }
		elseif tokenValue == "null" then
			return { kind = Kind.NULL, loc = self:loc(token) }
		end
		return {
			kind = Kind.ENUM,
			value = tokenValue,
			loc = self:loc(token),
		}
	end
	if kind == TokenKind.DOLLAR and not isConst then
		return self:parseVariable()
	end

	error(self:unexpected())
end

function Parser:parseStringLiteral()
	local token = self._lexer.token
	self._lexer:advance()
	return {
		kind = Kind.STRING,
		value = token.value,
		block = token.kind == TokenKind.BLOCK_STRING,
		loc = self:loc(token),
	}
end

function Parser:parseList(isConst: boolean)
	local start = self._lexer.token
	local function item()
		return self:parseValueLiteral(isConst)
	end
	return {
		kind = Kind.LIST,
		values = self:any(TokenKind.BRACKET_L, item, TokenKind.BRACKET_R),
		loc = self:loc(start),
	}
end

function Parser:parseObject(isConst: boolean)
	local start = self._lexer.token
	local function item()
		return self:parseObjectField(isConst)
	end
	return {
		kind = Kind.OBJECT,
		fields = self:any(TokenKind.BRACE_L, item, TokenKind.BRACE_R),
		loc = self:loc(start),
	}
end

function Parser:parseObjectField(isConst: boolean)
	local start = self._lexer.token
	local name = self:parseName()
	self:expectToken(TokenKind.COLON)

	return {
		kind = Kind.OBJECT_FIELD,
		name = name,
		value = self:parseValueLiteral(isConst),
		loc = self:loc(start),
	}
end

function Parser:parseDirectives(isConst)
	local directives = {}
	while self:peek(TokenKind.AT) do
		table.insert(directives, self:parseDirective(isConst))
	end
	return directives
end

function Parser:parseDirective(isConst)
	local start = self._lexer.token
	self:expectToken(TokenKind.AT)
	return {
		kind = Kind.DIRECTIVE,
		name = self:parseName(),
		arguments = self:parseArguments(isConst),
		loc = self:loc(start),
	}
end

function Parser:parseTypeReference()
	local start = self._lexer.token

	local type_

	if self:expectOptionalToken(TokenKind.BRACKET_L) then
		local innerType = self:parseTypeReference()
		self:expectToken(TokenKind.BRACKET_R)
		type_ = {
			kind = Kind.LIST_TYPE,
			type = innerType,
			loc = self:loc(start),
		}
	else
		type_ = self:parseNamedType()
	end

	if self:expectOptionalToken(TokenKind.BANG) then
		return {
			kind = Kind.NON_NULL_TYPE,
			type = type_,
			loc = self:loc(start),
		}
	end

	return type_
end

function Parser:parseNamedType()
	local start = self._lexer.token
	return {
		kind = Kind.NAMED_TYPE,
		name = self:parseName(),
		loc = self:loc(start),
	}
end

function Parser:parseTypeSystemDefinition()
	local keywordToken
	if self:peekDescription() then
		keywordToken = self._lexer:lookahead()
	else
		keywordToken = self._lexer.token
	end

	if keywordToken.kind == TokenKind.NAME then
		local tokenValue = keywordToken.value
		if tokenValue == "schema" then
			return self:parseSchemaDefinition()
		elseif tokenValue == "scalar" then
			return self:parseScalarTypeDefinition()
		elseif tokenValue == "type" then
			return self:parseObjectTypeDefinition()
		elseif tokenValue == "interface" then
			return self:parseInterfaceTypeDefinition()
		elseif tokenValue == "union" then
			return self:parseUnionTypeDefinition()
		elseif tokenValue == "enum" then
			return self:parseEnumTypeDefinition()
		elseif tokenValue == "input" then
			return self:parseInputObjectTypeDefinition()
		elseif tokenValue == "directive" then
			return self:parseDirectiveDefinition()
		end
	end

	error(self:unexpected(keywordToken))
end

function Parser:peekDescription()
	return self:peek(TokenKind.STRING) or self:peek(TokenKind.BLOCK_STRING)
end

function Parser:parseDescription()
	if self:peekDescription() then
		return self:parseStringLiteral()
	end
end

function Parser:parseSchemaDefinition()
	local start = self._lexer.token
	local description = self:parseDescription()
	self:expectKeyword("schema")
	local directives = self:parseDirectives(true)
	local operationTypes = self:many(
		TokenKind.BRACE_L,
		self.parseOperationTypeDefinition,
		TokenKind.BRACE_R
	)
	return {
		kind = Kind.SCHEMA_DEFINITION,
		description = description,
		directives = directives,
		operationTypes = operationTypes,
		loc = self:loc(start),
	}
end

function Parser:parseOperationTypeDefinition()
	local start = self._lexer.token

	local operation = self:parseOperationType()
	self:expectToken(TokenKind.COLON)
	local type_ = self:parseNamedType()
	return {
		kind = Kind.OPERATION_TYPE_DEFINITION,
		operation = operation,
		type = type_,
		loc = self:loc(start),
	}
end

function Parser:parseScalarTypeDefinition()
	local start = self._lexer.token
	local description = self:parseDescription()
	self:expectKeyword("scalar")
	local name = self:parseName()
	local directives = self:parseDirectives(true)
	return {
		kind = Kind.SCALAR_TYPE_DEFINITION,
		description = description,
		name = name,
		directives = directives,
		loc = self:loc(start),
	}
end

function Parser:parseObjectTypeDefinition()
	local start = self._lexer.token
	local description = self:parseDescription()
	self:expectKeyword("type")
	local name = self:parseName()
	local interfaces = self:parseImplementsInterfaces()
	local directives = self:parseDirectives(true)
	local fields = self:parseFieldsDefinition()
	return {
		kind = Kind.OBJECT_TYPE_DEFINITION,
		description = description,
		name = name,
		interfaces = interfaces,
		directives = directives,
		fields = fields,
		loc = self:loc(start),
	}
end

function Parser:parseImplementsInterfaces()
	if self:expectOptionalKeyword("implements") then
		return self:delimitedMany(TokenKind.AMP, self.parseNamedType)
	end
	return {}
end

function Parser:parseFieldsDefinition()
	return self:optionalMany(TokenKind.BRACE_L, self.parseFieldDefinition, TokenKind.BRACE_R)
end

function Parser:parseFieldDefinition()
	local start = self._lexer.token
	local description = self:parseDescription()
	local name = self:parseName()
	local args = self:parseArgumentDefs()
	self:expectToken(TokenKind.COLON)
	local type_ = self:parseTypeReference()
	local directives = self:parseDirectives(true)
	return {
		kind = Kind.FIELD_DEFINITION,
		description = description,
		name = name,
		arguments = args,
		type = type_,
		directives = directives,
		loc = self:loc(start),
	}
end

function Parser:parseArgumentDefs()
	return self:optionalMany(TokenKind.PAREN_L, self.parseInputValueDef, TokenKind.PAREN_R)
end

function Parser:parseInputValueDef()
	local start = self._lexer.token
	local description = self:parseDescription()
	local name = self:parseName()
	self:expectToken(TokenKind.COLON)
	local type_ = self:parseTypeReference()
	local defaultValue
	if self:expectOptionalToken(TokenKind.EQUALS) then
		defaultValue = self:parseValueLiteral(true)
	end
	local directives = self:parseDirectives(true)
	return {
		kind = Kind.INPUT_VALUE_DEFINITION,
		description = description,
		name = name,
		type = type_,
		defaultValue = defaultValue,
		directives = directives,
		loc = self:loc(start),
	}
end

function Parser:parseInterfaceTypeDefinition()
	local start = self._lexer.token
	local description = self:parseDescription()
	self:expectKeyword("interface")
	local name = self:parseName()
	local interfaces = self:parseImplementsInterfaces()
	local directives = self:parseDirectives(true)
	local fields = self:parseFieldsDefinition()
	return {
		kind = Kind.INTERFACE_TYPE_DEFINITION,
		description = description,
		name = name,
		interfaces = interfaces,
		directives = directives,
		fields = fields,
		loc = self:loc(start),
	}
end

function Parser:parseUnionTypeDefinition()
	local start = self._lexer.token
	local description = self:parseDescription()
	self:expectKeyword("union")
	local name = self:parseName()
	local directives = self:parseDirectives(true)
	local types = self:parseUnionMemberTypes()
	return {
		kind = Kind.UNION_TYPE_DEFINITION,
		description = description,
		name = name,
		directives = directives,
		types = types,
		loc = self:loc(start),
	}
end

function Parser:parseUnionMemberTypes()
	local types = {}
	if self:expectOptionalToken(TokenKind.EQUALS) then
		self:expectOptionalToken(TokenKind.PIPE)
		repeat
			table.insert(types, self:parseNamedType())
		until not self:expectOptionalToken(TokenKind.PIPE)
	end
	return types
end

function Parser:parseEnumTypeDefinition()
	local start = self._lexer.token
	local description = self:parseDescription()
	self:expectKeyword("enum")
	local name = self:parseName()
	local directives = self:parseDirectives(true)
	local values = self:parseEnumValuesDefinition()
	return {
		kind = Kind.ENUM_TYPE_DEFINITION,
		description = description,
		name = name,
		directives = directives,
		values = values,
		loc = self:loc(start),
	}
end

function Parser:parseEnumValuesDefinition()
	return self:optionalMany(TokenKind.BRACE_L, self.parseEnumValueDefinition, TokenKind.BRACE_R)
end

function Parser:parseEnumValueDefinition()
	local start = self._lexer.token
	local description = self:parseDescription()
	local name = self:parseName()
	local directives = self:parseDirectives(true)
	return {
		kind = Kind.ENUM_VALUE_DEFINITION,
		description = description,
		name = name,
		directives = directives,
		loc = self:loc(start),
	}
end

function Parser:parseInputObjectTypeDefinition()
	local start = self._lexer.token
	local description = self:parseDescription()
	self:expectKeyword("input")
	local name = self:parseName()
	local directives = self:parseDirectives(true)
	local fields = self:parseInputFieldsDefinition()
	return {
		kind = Kind.INPUT_OBJECT_TYPE_DEFINITION,
		description = description,
		name = name,
		directives = directives,
		fields = fields,
		loc = self:loc(start),
	}
end

function Parser:parseInputFieldsDefinition()
	return self:optionalMany(TokenKind.BRACE_L, self.parseInputValueDef, TokenKind.BRACE_R)
end

function Parser:parseTypeSystemExtension()
	local keywordToken = self._lexer:lookahead()

	if keywordToken.kind == TokenKind.NAME then
		local tokenValue = keywordToken.value
		if tokenValue == "schema" then
			return self:parseSchemaExtension()
		elseif tokenValue == "scalar" then
			return self:parseScalarTypeExtension()
		elseif tokenValue == "type" then
			return self:parseObjectTypeExtension()
		elseif tokenValue == "interface" then
			return self:parseInterfaceTypeExtension()
		elseif tokenValue == "union" then
			return self:parseUnionTypeExtension()
		elseif tokenValue == "enum" then
			return self:parseEnumTypeExtension()
		elseif tokenValue == "input" then
			return self:parseInputObjectTypeExtension()
		end
	end

	error(self:unexpected(keywordToken))
end

function Parser:parseSchemaExtension()
	local start = self._lexer.token
	self:expectKeyword("extend")
	self:expectKeyword("schema")
	local directives = self:parseDirectives(true)
	local operationTypes = self:optionalMany(
		TokenKind.BRACE_L,
		self.parseOperationTypeDefinition,
		TokenKind.BRACE_R
	)
	if #directives == 0 and #operationTypes == 0 then
		error(self:unexpected())
	end
	return {
		kind = Kind.SCHEMA_EXTENSION,
		directives = directives,
		operationTypes = operationTypes,
		loc = self:loc(start),
	}
end

function Parser:parseScalarTypeExtension()
	local start = self._lexer.token
	self:expectKeyword("extend")
	self:expectKeyword("scalar")
	local name = self:parseName()
	local directives = self:parseDirectives(true)
	if #directives == 0 then
		error(self:unexpected())
	end
	return {
		kind = Kind.SCALAR_TYPE_EXTENSION,
		name = name,
		directives = directives,
		loc = self:loc(start),
	}
end

function Parser:parseObjectTypeExtension()
	local start = self._lexer.token
	self:expectKeyword("extend")
	self:expectKeyword("type")
	local name = self:parseName()
	local interfaces = self:parseImplementsInterfaces()
	local directives = self:parseDirectives(true)
	local fields = self:parseFieldsDefinition()
	if #interfaces == 0 and #directives == 0 and #fields == 0 then
		error(self:unexpected())
	end
	return {
		kind = Kind.OBJECT_TYPE_EXTENSION,
		name = name,
		interfaces = interfaces,
		directives = directives,
		fields = fields,
		loc = self:loc(start),
	}
end

function Parser:parseInterfaceTypeExtension()
	local start = self._lexer.token
	self:expectKeyword("extend")
	self:expectKeyword("interface")
	local name = self:parseName()
	local interfaces = self:parseImplementsInterfaces()
	local directives = self:parseDirectives(true)
	local fields = self:parseFieldsDefinition()
	if #interfaces == 0 and #directives == 0 and #fields == 0 then
		error(self:unexpected())
	end
	return {
		kind = Kind.INTERFACE_TYPE_EXTENSION,
		name = name,
		interfaces = interfaces,
		directives = directives,
		fields = fields,
		loc = self:loc(start),
	}
end

function Parser:parseUnionTypeExtension()
	local start = self._lexer.token
	self:expectKeyword("extend")
	self:expectKeyword("union")
	local name = self:parseName()
	local directives = self:parseDirectives(true)
	local types = self:parseUnionMemberTypes()
	if #directives == 0 and #types == 0 then
		error(self:unexpected())
	end
	return {
		kind = Kind.UNION_TYPE_EXTENSION,
		name = name,
		directives = directives,
		types = types,
		loc = self:loc(start),
	}
end

function Parser:parseEnumTypeExtension()
	local start = self._lexer.token
	self:expectKeyword("extend")
	self:expectKeyword("enum")
	local name = self:parseName()
	local directives = self:parseDirectives(true)
	local values = self:parseEnumValuesDefinition()
	if #directives == 0 and #values == 0 then
		error(self:unexpected())
	end
	return {
		kind = Kind.ENUM_TYPE_EXTENSION,
		name = name,
		directives = directives,
		values = values,
		loc = self:loc(start),
	}
end

function Parser:parseInputObjectTypeExtension()
	local start = self._lexer.token
	self:expectKeyword("extend")
	self:expectKeyword("input")
	local name = self:parseName()
	local directives = self:parseDirectives(true)
	local fields = self:parseInputFieldsDefinition()
	if #directives == 0 and #fields == 0 then
		error(self:unexpected())
	end
	return {
		kind = Kind.INPUT_OBJECT_TYPE_EXTENSION,
		name = name,
		directives = directives,
		fields = fields,
		loc = self:loc(start),
	}
end

function Parser:parseDirectiveDefinition()
	local start = self._lexer.token
	local description = self:parseDescription()
	self:expectKeyword("directive")
	self:expectToken(TokenKind.AT)
	local name = self:parseName()
	local args = self:parseArgumentDefs()
	local repeatable = self:expectOptionalKeyword("repeatable")
	self:expectKeyword("on")
	local locations = self:parseDirectiveLocations()
	return {
		kind = Kind.DIRECTIVE_DEFINITION,
		description = description,
		name = name,
		arguments = args,
		repeatable = repeatable,
		locations = locations,
		loc = self:loc(start),
	}
end

function Parser:parseDirectiveLocations()
	self:expectOptionalToken(TokenKind.PIPE)
	local locations = {}
	repeat
		table.insert(locations, self:parseDirectiveLocation())
	until not self:expectOptionalToken(TokenKind.PIPE)
	return locations
end

function Parser:parseDirectiveLocation()
	local start = self._lexer.token
	local name = self:parseName()
	if DirectiveLocation[name.value] ~= nil then
		return name
	end
	error(self:unexpected(start))
end

function Parser:loc(startToken)
	if (self._options and self._options.noLocation) ~= true then
		return Location.new(startToken, self._lexer.lastToken, self._lexer.source)
	end
	return nil
end

function Parser:peek(kind): boolean
	return self._lexer.token.kind == kind
end

function Parser:expectToken(kind)
	local token = self._lexer.token
	if token.kind == kind then
		self._lexer:advance()
		return token
	end

	error(
		syntaxError(
			self._lexer.source,
			token.start,
			"Expected " .. getTokenKindDesc(kind) .. ", found " .. getTokenDesc(token) .. "."
		)
	)
end

function Parser:expectOptionalToken(kind)
	local token = self._lexer.token
	if token.kind == kind then
		self._lexer:advance()
		return token
	end
	return nil
end

function Parser:expectKeyword(value: string)
	local token = self._lexer.token
	if token.kind == TokenKind.NAME and token.value == value then
		self._lexer:advance()
	else
		error(
			syntaxError(
				self._lexer.source,
				token.start,
				'Expected "' .. value .. '", found ' .. getTokenDesc(token) .. "."
			)
		)
	end
end

function Parser:expectOptionalKeyword(value: string): boolean
	local token = self._lexer.token
	if token.kind == TokenKind.NAME and token.value == value then
		self._lexer:advance()
		return true
	end
	return false
end

function Parser:unexpected(atToken)
	local token = atToken ~= nil and atToken or self._lexer.token
	return syntaxError(self._lexer.source, token.start, "Unexpected " .. getTokenDesc(token) .. ".")
end

function Parser:any(openKind, parseFn, closeKind)
	self:expectToken(openKind)
	local nodes = {}
	while not self:expectOptionalToken(closeKind) do
		table.insert(nodes, parseFn(self))
	end
	return nodes
end

function Parser:optionalMany(openKind, parseFn, closeKind)
	if self:expectOptionalToken(openKind) then
		local nodes = {}
		repeat
			table.insert(nodes, parseFn(self))
		until self:expectOptionalToken(closeKind)
		return nodes
	end
	return {}
end

function Parser:many(openKind, parseFn, closeKind)
	self:expectToken(openKind)
	local nodes = {}
	repeat
		table.insert(nodes, parseFn(self))
	until self:expectOptionalToken(closeKind)
	return nodes
end

function Parser:delimitedMany(delimiterKind, parseFn)
	self:expectOptionalToken(delimiterKind)

	local nodes = {}
	repeat
		table.insert(nodes, parseFn(self))
	until not self:expectOptionalToken(delimiterKind)
	return nodes
end

function getTokenDesc(token)
	local value = token.value
	return getTokenKindDesc(token.kind) .. (value ~= nil and ' "' .. value .. '"' or "")
end

function getTokenKindDesc(kind)
	return isPunctuatorTokenKind(kind) and '"' .. kind .. '"' or kind
end

return {
	Parser = Parser,
	parse = parse,
	parseValue = parseValue,
	parseType = parseType,
}