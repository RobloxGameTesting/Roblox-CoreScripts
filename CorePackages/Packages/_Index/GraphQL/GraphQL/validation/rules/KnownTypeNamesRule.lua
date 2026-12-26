-- 3 of 4 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local parent2 = script.Parent.Parent.Parent
local parent3 = parent2.Parent
local jsutils = parent2.jsutils

local LuauPolyfill = require(parent3.LuauPolyfill)
local Array = LuauPolyfill.Array
local Map = LuauPolyfill.Map
local Object = LuauPolyfill.Object

local didYouMean = require(jsutils.didYouMean).didYouMean
local suggestionList = require(jsutils.suggestionList).suggestionList
local GraphQLError = require(parent2.error.GraphQLError).GraphQLError
local language = parent2.language
local predicates = require(language.predicates)
local isTypeDefinitionNode = predicates.isTypeDefinitionNode
local isTypeSystemDefinitionNode = predicates.isTypeSystemDefinitionNode
local isTypeSystemExtensionNode = predicates.isTypeSystemExtensionNode
local kind = parent2.type
local specifiedScalarTypes = require(kind.scalars).specifiedScalarTypes
local introspectionTypes = require(kind.introspection).introspectionTypes

local KnownTypeNamesRule = {}

local standardTypeNames
local isStandardTypeName
local isSDLNode

function KnownTypeNamesRule.KnownTypeNamesRule(context)
	local schema = context:getSchema()

	local existingTypesMap = Map.new()
	if schema then
		existingTypesMap = schema:getTypeMap()
	end

	local definedTypes = {}
	for _, def in ipairs(context:getDocument().definitions) do
		if isTypeDefinitionNode(def) then
			definedTypes[def.name.value] = true
		end
	end

	local typeNames = Array.concat(
		existingTypesMap:keys(),
		Object.keys(definedTypes)
	)

	return {
		NamedType = function(_self, node, _1, parent, _2, ancestors)
			local typeName = node.name.value

			if not existingTypesMap:get(typeName) and not definedTypes[typeName] then
				local definitionNode = ancestors[3] or parent
				local isSDL = definitionNode ~= nil and isSDLNode(definitionNode)
				if isSDL and isStandardTypeName(typeName) then
					return
				end

				local suggestedTypes = suggestionList(
					typeName,
					isSDL and Array.concat(standardTypeNames, typeNames) or typeNames
				)

				context:reportError(
					GraphQLError.new(
						('Unknown type "%s".'):format(typeName) .. didYouMean(suggestedTypes),
						node
					)
				)
			end
		end,
	}
end

standardTypeNames = Array.map(
	Array.concat(specifiedScalarTypes, introspectionTypes),
	function(p)
		return p.name
	end
)

function isStandardTypeName(typeName: string): boolean
	return Array.indexOf(standardTypeNames, typeName) ~= -1
end

function isSDLNode(value)
	return not Array.isArray(value) and (isTypeSystemDefinitionNode(value) or isTypeSystemExtensionNode(value))
end

return KnownTypeNamesRule