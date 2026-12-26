-- 1 of 2 functions is the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and takes its names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local GraphQLError = require(Package.error.GraphQLError).GraphQLError
local print_ = require(Package.language.printer).print
local definition = require(Package.type.definition)
local isInputType = definition.isInputType
local typeFromAST = require(Package.utilities.typeFromAST).typeFromAST

local VariablesAreInputTypesRule = {}

function VariablesAreInputTypesRule.VariablesAreInputTypesRule(context)
	return {
		VariableDefinition = function(_self, node)
			local type_ = typeFromAST(context:getSchema(), node.type)

			if type_ and not isInputType(type_) then
				local variableName = node.variable.name.value
				local typeName = print_(node.type)

				context:reportError(
					GraphQLError.new(
						('Variable "$%s" cannot be non-input type "%s".'):format(
							variableName,
							typeName
						),
						node.type
					)
				)
			end
		end,
	}
end

return VariablesAreInputTypesRule