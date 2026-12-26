-- 9 of 10 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local parent = Package.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array

local Map = LuauPolyfill.Map

local jsutils = Package.jsutils
local ObjMap = require(jsutils.ObjMap)

local language = Package.language
local Kind = require(language.kinds).Kind
local visitor = require(language.visitor)
local visit = visitor.visit

local ast2 = require(language.ast)

local GraphQLError = require(Package.error.GraphQLError)

local UtilitiesTypeInfo = require(Package.utilities.TypeInfo)
local TypeInfo = UtilitiesTypeInfo.TypeInfo
local visitWithTypeInfo = UtilitiesTypeInfo.visitWithTypeInfo

local schema2 = require(Package.type.schema)

local directives = require(Package.type.directives)

local definition = require(Package.type.definition)

local ASTValidationContext = ({})
local ASTValidationContextMetatable = { __index = ASTValidationContext }

function ASTValidationContext.new(ast, onError)
	return setmetatable({
		_ast = ast,
		_fragments = nil,
		_fragmentSpreads = {},
		_recursivelyReferencedFragments = {},
		_onError = onError,
	}, ASTValidationContextMetatable)
end

function ASTValidationContext:reportError(message)
	self._onError(message)
end

function ASTValidationContext:getDocument()
	return self._ast
end

function ASTValidationContext:getFragment(name: string)
	local fragments

	if self._fragments then
		fragments = self._fragments
	else
		fragments = {}
		for _, defNode in ipairs(self:getDocument().definitions) do
			if defNode.kind == Kind.FRAGMENT_DEFINITION then
				fragments[defNode.name.value] = defNode
			end
		end
		self._fragments = fragments
	end
	return fragments[name]
end

function ASTValidationContext:getFragmentSpreads(node)
	local spreads = self._fragmentSpreads[node] or {}
	if not self._fragmentSpreads[node] then
		local setsToVisit = { node }
		while #setsToVisit ~= 0 do
			local set = table.remove(setsToVisit)
			for _, selection in ipairs(set.selections) do
				if selection.kind == Kind.FRAGMENT_SPREAD then
					table.insert(spreads, selection)
				elseif selection.selectionSet then
					table.insert(setsToVisit, selection.selectionSet)
				end
			end
		end

		self._fragmentSpreads[node] = spreads
	end
	return spreads
end

function ASTValidationContext:getRecursivelyReferencedFragments(operation)
	local fragments = self._recursivelyReferencedFragments[operation] or {}
	if not self._recursivelyReferencedFragments[operation] then
		local collectedNames = {}
		local nodesToVisit = { operation.selectionSet }
		while #nodesToVisit ~= 0 do
			local node = table.remove(nodesToVisit)
			for _, spread in ipairs(self:getFragmentSpreads(node)) do
				local fragName = spread.name.value
				if collectedNames[fragName] ~= true then
					collectedNames[fragName] = true
					local fragment = self:getFragment(fragName)
					if fragment then
						table.insert(fragments, fragment)
						table.insert(nodesToVisit, fragment.selectionSet)
					end
				end
			end
		end
		self._recursivelyReferencedFragments[operation] = fragments
	end
	return fragments
end

local SDLValidationContext = (setmetatable(
	{},
	{ __index = ASTValidationContext }
))

local SDLValidationContextMetatable = { __index = SDLValidationContext }

function SDLValidationContext.new(ast, schema, onError)
	local self = ASTValidationContext.new(ast, onError)
	self._schema = schema
	return setmetatable(self, SDLValidationContextMetatable)
end

function SDLValidationContext:getSchema()
	return self._schema
end

local ValidationContext = (setmetatable({}, { __index = ASTValidationContext }))
local ValidationContextMetatable = { __index = ValidationContext }

function ValidationContext.new(schema, ast, typeInfo, onError)
	local self = ASTValidationContext.new(ast, onError)
	self._schema = schema
	self._typeInfo = typeInfo
	self._variableUsages = Map.new()

	self._recursiveVariableUsages = Map.new()
	return setmetatable(self, ValidationContextMetatable)
end

function ValidationContext:getSchema()
	return self._schema
end

function ValidationContext:getVariableUsages(node)
	local usages = self._variableUsages[node]
	if not usages then
		local newUsages = {}
		local typeInfo = TypeInfo.new(self._schema)
		visit(
			node,
			visitWithTypeInfo(typeInfo, {
				VariableDefinition = function(): boolean
					return false
				end,
				Variable = function(_self, variable)
					table.insert(newUsages, {
						node = variable,
						type = typeInfo:getInputType(),
						defaultValue = typeInfo:getDefaultValue(),
					})
				end,
			})
		)
		usages = newUsages
		self._variableUsages[node] = usages
	end

	return usages
end

function ValidationContext:getRecursiveVariableUsages(operation)
	local usages = self._recursiveVariableUsages[operation]
	if not usages then
		usages = self:getVariableUsages(operation)
		for _, frag in ipairs(self:getRecursivelyReferencedFragments(operation)) do
			usages = Array.concat(usages, self:getVariableUsages(frag))
		end
		self._recursiveVariableUsages[operation] = usages
	end
	return usages
end

function ValidationContext:getType()
	return self._typeInfo:getType()
end

function ValidationContext:getParentType()
	return self._typeInfo:getParentType()
end

function ValidationContext:getInputType()
	return self._typeInfo:getInputType()
end

function ValidationContext:getParentInputType()
	return self._typeInfo:getParentInputType()
end

function ValidationContext:getFieldDef()
	return self._typeInfo:getFieldDef()
end

function ValidationContext:getDirective()
	return self._typeInfo:getDirective()
end

function ValidationContext:getArgument()
	return self._typeInfo:getArgument()
end

function ValidationContext:getEnumValue()
	return self._typeInfo:getEnumValue()
end

return {
	ASTValidationContext = ASTValidationContext,
	SDLValidationContext = SDLValidationContext,
	ValidationContext = ValidationContext,
}