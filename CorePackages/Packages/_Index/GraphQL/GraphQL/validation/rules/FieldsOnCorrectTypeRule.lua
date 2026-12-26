-- 4 of 5 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local jsutils = Package.jsutils
local parent = Package.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array

local didYouMean = require(jsutils.didYouMean).didYouMean
local suggestionList = require(jsutils.suggestionList).suggestionList
local naturalCompare = require(jsutils.naturalCompare).naturalCompare
local GraphQLError = require(Package.error.GraphQLError).GraphQLError
local definition = require(Package.type.definition)
local isObjectType = definition.isObjectType
local isInterfaceType = definition.isInterfaceType
local isAbstractType = definition.isAbstractType

local getSuggestedFieldNames
local getSuggestedTypeNames

local FieldsOnCorrectTypeRule = {}

function FieldsOnCorrectTypeRule.FieldsOnCorrectTypeRule(context)
	return {
		Field = function(_self, node)
			local type_ = context:getParentType()
			if type_ and not context:getFieldDef() then
				local schema = context:getSchema()
				local fieldName = node.name.value

				local suggestion = didYouMean(
					"to use an inline fragment on",
					getSuggestedTypeNames(schema, type_, fieldName)
				)

				if suggestion == "" then
					suggestion = didYouMean(getSuggestedFieldNames(type_, fieldName))
				end

				context:reportError(
					GraphQLError.new(
						('Cannot query field "%s" on type "%s".'):format(fieldName, type_.name) .. suggestion,
						node
					)
				)
			end
		end,
	}
end

function getSuggestedTypeNames(schema, type_, fieldName)
	if not isAbstractType(type_) then
		return {}
	end

	local suggestedTypes = {}
	local usageCount = {}

	for _, possibleType in ipairs(schema:getPossibleTypes(type_)) do
		if not possibleType:getFields():get(fieldName) then
			continue
		end

		suggestedTypes[possibleType] = true
		usageCount[possibleType.name] = 1

		for _, possibleInterface in ipairs(possibleType:getInterfaces()) do
			if not possibleInterface:getFields():get(fieldName) then
				continue
			end

			suggestedTypes[possibleInterface] = true
			usageCount[possibleInterface.name] = (usageCount[possibleInterface.name] or 0) + 1
		end
	end

	local suggestions = {}
	for suggestedType, _ in pairs(suggestedTypes) do
		table.insert(suggestions, suggestedType)
	end
	Array.sort(suggestions, function(typeA, typeB)
		local usageCountDiff = usageCount[typeB.name] - usageCount[typeA.name]
		if usageCountDiff ~= 0 then
			return usageCountDiff
		end

		if isInterfaceType(typeA) and schema:isSubType(typeA, typeB) then
			return -1
		end
		if isInterfaceType(typeB) and schema:isSubType(typeB, typeA) then
			return 1
		end

		return naturalCompare(typeA.name, typeB.name)
	end)
	return Array.map(suggestions, function(suggestion)
		return suggestion.name
	end)
end

function getSuggestedFieldNames(type_, fieldName)
	if isObjectType(type_) or isInterfaceType(type_) then
		local possibleFieldNames = type_:getFields():keys()
		return suggestionList(fieldName, possibleFieldNames)
	end

	return {}
end

return FieldsOnCorrectTypeRule