-- 3 of 3 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local root = script.Parent.Parent.Parent
local GraphQLError = require(root.error.GraphQLError).GraphQLError

local exports = {}

function exports.UniqueVariableNamesRule(context)
	local knownVariableNames = {}
	return {
		OperationDefinition = function()
			knownVariableNames = {}
		end,
		VariableDefinition = function(_self, node)
			local variableName = node.variable.name.value
			if knownVariableNames[variableName] then
				context:reportError(
					GraphQLError.new(
						('There can be only one variable named "$%s".'):format(variableName),
						{ knownVariableNames[variableName], node.variable.name }
					)
				)
			else
				knownVariableNames[variableName] = node.variable.name
			end
		end,
	}
end

return exports