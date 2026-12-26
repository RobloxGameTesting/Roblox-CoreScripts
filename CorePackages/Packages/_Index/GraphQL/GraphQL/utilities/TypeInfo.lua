-- 13 of 14 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local parent = script.Parent.Parent
local parent2 = parent.Parent
local LuauPolyfill = require(parent2.LuauPolyfill)
local Array = LuauPolyfill.Array

local luaUtils = parent.luaUtils
local NULL = require(luaUtils.null)

local language = parent.language
local kind = parent.type

local languageVisitor = require(language.visitor)
local ast = require(language.ast)

local Kind = require(language.kinds).Kind
local isNode = ast.isNode
local getVisitFn = languageVisitor.getVisitFn

local schema2 = require(kind.schema)

local directives = require(kind.directives)

local definition = require(kind.definition)

local isObjectType = definition.isObjectType
local isInterfaceType = definition.isInterfaceType
local isEnumType = definition.isEnumType
local isInputObjectType = definition.isInputObjectType
local isListType = definition.isListType
local isCompositeType = definition.isCompositeType
local isInputType = definition.isInputType
local isOutputType = definition.isOutputType
local getNullableType = definition.getNullableType
local getNamedType = definition.getNamedType
local introspection = require(kind.introspection)
local SchemaMetaFieldDef = introspection.SchemaMetaFieldDef
local TypeMetaFieldDef = introspection.TypeMetaFieldDef
local TypeNameMetaFieldDef = introspection.TypeNameMetaFieldDef

local typeFromAST = require(parent.utilities.typeFromAST).typeFromAST

local function unwrapNull(value) -- 6 equivalent calls inferred from this helper
	if value == NULL then
		return nil
	end
	return value
end

local TypeInfo = ({})
local TypeInfoMetatable = { __index = TypeInfo }

local getFieldDef

function TypeInfo.new(schema, getFieldDefFn, initialType)
	local self = (setmetatable({}, TypeInfoMetatable))
	self._schema = schema
	self._typeStack = {}
	self._parentTypeStack = {}
	self._inputTypeStack = {}
	self._fieldDefStack = {}
	self._defaultValueStack = {}
	self._directive = nil
	self._argument = nil
	self._enumValue = nil
	self._getFieldDef = getFieldDefFn or getFieldDef

	if initialType then
		if isInputType(initialType) then
			table.insert(self._inputTypeStack, initialType)
		end
		if isCompositeType(initialType) then
			table.insert(self._parentTypeStack, initialType)
		end
		if isOutputType(initialType) then
			table.insert(self._typeStack, initialType)
		end
	end

	return self
end

function TypeInfo:getType()
	if #self._typeStack > 0 then
		return unwrapNull(self._typeStack[#self._typeStack]) -- inferred equivalent call
	end
	return nil
end

function TypeInfo:getParentType()
	if #self._parentTypeStack > 0 then
		return unwrapNull(self._parentTypeStack[#self._parentTypeStack]) -- inferred equivalent call
	end
	return nil
end

function TypeInfo:getInputType()
	if #self._inputTypeStack > 0 then
		return unwrapNull(self._inputTypeStack[#self._inputTypeStack]) -- inferred equivalent call
	end
	return nil
end

function TypeInfo:getParentInputType()
	if #self._inputTypeStack > 1 then
		return unwrapNull(self._inputTypeStack[#self._inputTypeStack - 1]) -- inferred equivalent call
	end
	return nil
end

function TypeInfo:getFieldDef()
	if #self._fieldDefStack > 0 then
		return unwrapNull(self._fieldDefStack[#self._fieldDefStack]) -- inferred equivalent call
	end
	return nil
end

function TypeInfo:getDefaultValue()
	if #self._defaultValueStack > 0 then
		return unwrapNull(self._defaultValueStack[#self._defaultValueStack]) -- inferred equivalent call
	end
	return nil
end

function TypeInfo:getDirective()
	return self._directive
end

function TypeInfo:getArgument()
	return self._argument
end

function TypeInfo:getEnumValue()
	return self._enumValue
end

function TypeInfo:enter(node)
	local schema = self._schema

	local nodeKind = node.kind
	if nodeKind == Kind.SELECTION_SET then
		local namedType = getNamedType(self:getType())
		table.insert(self._parentTypeStack, if isCompositeType(namedType) then namedType else NULL)
	elseif nodeKind == Kind.FIELD then
		local parentType = self:getParentType()
		local fieldDef
		local fieldType
		if parentType then
			fieldDef = self._getFieldDef(schema, parentType, node)
			if fieldDef then
				fieldType = fieldDef.type
			end
		end
		table.insert(self._fieldDefStack, fieldDef or NULL)

		table.insert(
			self._typeStack,
			if isOutputType(fieldType) then fieldType else NULL
		)
	elseif nodeKind == Kind.DIRECTIVE then
		self._directive = schema:getDirective(node.name.value)
	elseif nodeKind == Kind.OPERATION_DEFINITION then
		local type_
		local nodeOperation = node.operation
		if nodeOperation == "query" then
			type_ = schema:getQueryType()
		elseif nodeOperation == "mutation" then
			type_ = schema:getMutationType()
		elseif nodeOperation == "subscription" then
			type_ = schema:getSubscriptionType()
		end

		table.insert(
			self._typeStack,
			if isObjectType(type_) then type_ else NULL
		)
	elseif nodeKind == Kind.INLINE_FRAGMENT or nodeKind == Kind.FRAGMENT_DEFINITION then
		local typeConditionAST = node.typeCondition

		local outputType
		if typeConditionAST then
			outputType = typeFromAST(schema, typeConditionAST)
		else
			outputType = getNamedType(self:getType())
		end

		table.insert(
			self._typeStack,
			if isOutputType(outputType) then outputType else NULL
		)
	elseif nodeKind == Kind.VARIABLE_DEFINITION then
		local inputType = typeFromAST(schema, node.type)

		table.insert(
			self._inputTypeStack,
			if isInputType(inputType) then inputType else NULL
		)
	elseif nodeKind == Kind.ARGUMENT then
		local argDef
		local argType
		local _ref = self:getDirective()
		local fieldOrDirective = _ref or self:getFieldDef()
		if fieldOrDirective then
			argDef = Array.find(fieldOrDirective.args, function(arg)
				return arg.name == node.name.value
			end)
			if argDef then
				argType = argDef.type
			end
		end
		self._argument = argDef
		table.insert(self._defaultValueStack, if argDef then argDef.defaultValue else NULL)
		table.insert(self._inputTypeStack, if isInputType(argType) then argType else NULL)
	elseif nodeKind == Kind.LIST then
		local listType = getNullableType(self:getInputType())
		local itemType = if isListType(listType) then listType.ofType else listType

		table.insert(self._defaultValueStack, NULL)
		table.insert(self._inputTypeStack, if isInputType(itemType) then itemType else NULL)
	elseif nodeKind == Kind.OBJECT_FIELD then
		local objectType = getNamedType(self:getInputType())
		local inputFieldType
		local inputField
		if isInputObjectType(objectType) then
			inputField = objectType:getFields():get(node.name.value)
			if inputField then
				inputFieldType = inputField.type
			end
		end
		table.insert(self._defaultValueStack, if inputField then inputField.defaultValue else NULL)
		table.insert(
			self._inputTypeStack,
			if isInputType(inputFieldType) then inputFieldType else NULL
		)
	elseif nodeKind == Kind.ENUM then
		local enumType = getNamedType(self:getInputType())
		local enumValue
		if isEnumType(enumType) then
			enumValue = enumType:getValue(node.value)
		end
		self._enumValue = enumValue
	end
end

function TypeInfo:leave(node)
	local nodeKind = node.kind
	if nodeKind == Kind.SELECTION_SET then
		table.remove(self._parentTypeStack)
	elseif nodeKind == Kind.FIELD then
		table.remove(self._fieldDefStack)
		table.remove(self._typeStack)
	elseif nodeKind == Kind.DIRECTIVE then
		self._directive = nil
	elseif
		nodeKind == Kind.OPERATION_DEFINITION
		or nodeKind == Kind.INLINE_FRAGMENT
		or nodeKind == Kind.FRAGMENT_DEFINITION
	then
		table.remove(self._typeStack)
	elseif nodeKind == Kind.VARIABLE_DEFINITION then
		table.remove(self._inputTypeStack)
	elseif nodeKind == Kind.ARGUMENT then
		self._argument = nil
		table.remove(self._defaultValueStack)
		table.remove(self._inputTypeStack)
	elseif nodeKind == Kind.LIST or nodeKind == Kind.OBJECT_FIELD then
		table.remove(self._defaultValueStack)
		table.remove(self._inputTypeStack)
	elseif nodeKind == Kind.ENUM then
		self._enumValue = nil
	end
end

function getFieldDef(schema, parentType, fieldNode)
	local name = fieldNode.name.value

	if name == SchemaMetaFieldDef.name and schema:getQueryType() == parentType then
		return SchemaMetaFieldDef
	end
	if name == TypeMetaFieldDef.name and schema:getQueryType() == parentType then
		return TypeMetaFieldDef
	end
	if name == TypeNameMetaFieldDef.name and isCompositeType(parentType) then
		return TypeNameMetaFieldDef
	end
	if isObjectType(parentType) or isInterfaceType(parentType) then
		return parentType:getFields():get(name)
	end
	return nil
end

local function visitWithTypeInfo(typeInfo, visitor)
	return {
		enter = function(_self, node, ...)
			typeInfo:enter(node)
			local fn = getVisitFn(visitor, node.kind, false)
			if fn then
				local result = fn(visitor, node, ...)
				if result ~= nil then
					typeInfo:leave(node)
					if isNode(result) then
						typeInfo:enter(result)
					end
				end
				return result
			end
			return nil
		end,
		leave = function(_self, node, ...)
			local fn = getVisitFn(visitor, node.kind, true)
			local result
			if fn then
				result = fn(visitor, node, ...)
			end
			typeInfo:leave(node)
			return result
		end,
	}
end

return {
	TypeInfo = TypeInfo,
	visitWithTypeInfo = visitWithTypeInfo,
}