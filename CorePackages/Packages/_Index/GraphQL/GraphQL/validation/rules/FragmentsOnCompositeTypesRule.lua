-- 2 of 3 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local GraphQLError = require(Package.error.GraphQLError).GraphQLError
local language = Package.language
local print_ = require(language.printer).print
local isCompositeType = require(Package.type.definition).isCompositeType
local typeFromAST = require(Package.utilities.typeFromAST).typeFromAST

local FragmentsOnCompositeTypesRule = {}

function FragmentsOnCompositeTypesRule.FragmentsOnCompositeTypesRule(context)
	return {
		InlineFragment = function(_self, node)
			local typeCondition = node.typeCondition
			if typeCondition then
				local type_ = typeFromAST(context:getSchema(), typeCondition)
				if type_ and not isCompositeType(type_) then
					local typeStr = print_(typeCondition)
					context:reportError(
						GraphQLError.new(
							('Fragment cannot condition on non composite type "%s".'):format(
								typeStr
							),
							typeCondition
						)
					)
				end
			end
		end,
		FragmentDefinition = function(_self, node)
			local type_ = typeFromAST(context:getSchema(), node.typeCondition)
			if type_ and not isCompositeType(type_) then
				local typeStr = print_(node.typeCondition)
				context:reportError(
					GraphQLError.new(
						('Fragment "%s" cannot condition on non composite type "%s".'):format(
							node.name.value,
							typeStr
						),
						node.typeCondition
					)
				)
			end
		end,
	}
end

return FragmentsOnCompositeTypesRule