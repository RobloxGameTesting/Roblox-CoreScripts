-- 3 of 3 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local root = script.Parent.Parent.Parent
local GraphQLError = require(root.error.GraphQLError).GraphQLError

local exports = {}

function exports.NoUnusedVariablesRule(context)
	local variableDefs = {}

	return {
		OperationDefinition = {
			enter = function()
				variableDefs = {}
			end,
			leave = function(_self, operation)
				local variableNameUsed = {}
				local usages = context:getRecursiveVariableUsages(operation)

				for _, usage in ipairs(usages) do
					local node = usage.node
					variableNameUsed[node.name.value] = true
				end

				for _, variableDef in ipairs(variableDefs) do
					local variableName = variableDef.variable.name.value
					if variableNameUsed[variableName] ~= true then
						context:reportError(
							GraphQLError.new(
								operation.name and ('Variable "$%s" is never used in operation "%s".'):format(
									variableName,
									operation.name.value
								) or ('Variable "$%s" is never used.'):format(variableName),
								variableDef
							)
						)
					end
				end
			end,
		},
		VariableDefinition = function(_, variableDef)
			table.insert(variableDefs, variableDef)
		end,
	}
end

return exports