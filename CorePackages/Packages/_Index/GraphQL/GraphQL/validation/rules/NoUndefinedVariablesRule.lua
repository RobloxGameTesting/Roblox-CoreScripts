-- 4 of 4 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local root = script.Parent.Parent.Parent
local GraphQLError = require(root.error.GraphQLError).GraphQLError

local exports = {}

function exports.NoUndefinedVariablesRule(context)
	local variableNameDefined = {}

	return {
		OperationDefinition = {
			enter = function()
				variableNameDefined = {}
			end,
			leave = function(_self, operation)
				local usages = context:getRecursiveVariableUsages(operation)

				for _, usage in ipairs(usages) do
					local node = usage.node
					local varName = node.name.value
					if variableNameDefined[varName] ~= true then
						context:reportError(
							GraphQLError.new(
								operation.name and ('Variable "$%s" is not defined by operation "%s".'):format(
									varName,
									operation.name.value
								) or ('Variable "$%s" is not defined.'):format(varName),
								{ node, operation }
							)
						)
					end
				end
			end,
		},
		VariableDefinition = function(_self, node)
			variableNameDefined[node.variable.name.value] = true
		end,
	}
end

return exports