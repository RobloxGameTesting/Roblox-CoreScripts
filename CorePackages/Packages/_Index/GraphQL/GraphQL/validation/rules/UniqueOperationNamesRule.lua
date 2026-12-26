-- 3 of 3 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local root = script.Parent.Parent.Parent
local GraphQLError = require(root.error.GraphQLError).GraphQLError

local exports = {}

function exports.UniqueOperationNamesRule(context)
	local knownOperationNames = {}
	return {
		OperationDefinition = function(_self, node): boolean
			local operationName = node.name
			if operationName then
				if knownOperationNames[operationName.value] then
					context:reportError(
						GraphQLError.new(
							('There can be only one operation named "%s".'):format(
								operationName.value
							),
							{ knownOperationNames[operationName.value], operationName }
						)
					)
				else
					knownOperationNames[operationName.value] = operationName
				end
			end
			return false
		end,
		FragmentDefinition = function(): boolean
			return false
		end,
	}
end

return exports