-- 3 of 4 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local inspect = require(Package.jsutils.inspect).inspect
local GraphQLError = require(Package.error.GraphQLError).GraphQLError
local definition = require(Package.type.definition)
local isCompositeType = definition.isCompositeType
local utilities = Package.utilities
local typeFromAST = require(utilities.typeFromAST).typeFromAST
local typeComparators = require(utilities.typeComparators)
local doTypesOverlap = typeComparators.doTypesOverlap

local PossibleFragmentSpreadsRule = {}

local getFragmentType

function PossibleFragmentSpreadsRule.PossibleFragmentSpreadsRule(context)
	return {
		InlineFragment = function(_self, node)
			local fragType = context:getType()
			local parentType = context:getParentType()

			if
				isCompositeType(fragType)
				and isCompositeType(parentType)
				and not doTypesOverlap(context:getSchema(), fragType, parentType)
			then
				local parentTypeStr = inspect(parentType)
				local fragTypeStr = inspect(fragType)

				context:reportError(
					GraphQLError.new(
						('Fragment cannot be spread here as objects of type "%s" can never be of type "%s".'):format(
							parentTypeStr,
							fragTypeStr
						),
						node
					)
				)
			end
		end,
		FragmentSpread = function(_self, node)
			local fragName = node.name.value
			local fragType = getFragmentType(context, fragName)
			local parentType = context:getParentType()
			if fragType and parentType and not doTypesOverlap(context:getSchema(), fragType, parentType) then
				local parentTypeStr = inspect(parentType)
				local fragTypeStr = inspect(fragType)
				context:reportError(
					GraphQLError.new(
						('Fragment "%s" cannot be spread here as objects of type "%s" can never be of type "%s".'):format(
							fragName,
							parentTypeStr,
							fragTypeStr
						),
						node
					)
				)
			end
		end,
	}
end

function getFragmentType(context, name: string)
	local frag = context:getFragment(name)
	if frag then
		local type_ = typeFromAST(context:getSchema(), frag.typeCondition)
		if isCompositeType(type_) then
			return type_
		end
	end

	return nil
end

return PossibleFragmentSpreadsRule