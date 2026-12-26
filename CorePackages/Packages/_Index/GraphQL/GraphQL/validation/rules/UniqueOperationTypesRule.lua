-- 3 of 3 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local root = script.Parent.Parent.Parent
local GraphQLError = require(root.error.GraphQLError).GraphQLError

local exports = {}

function exports.UniqueOperationTypesRule(context)
	local schema = context:getSchema()
	local definedOperationTypes = {}

	local existingOperationTypes = schema and {
		query = schema:getQueryType(),
		mutation = schema:getMutationType(),
		subscription = schema:getSubscriptionType(),
	} or {}

	local function checkOperationTypes(_self, node): boolean
		local operationTypesNodes = node.operationTypes or {}

		for _, operationType in ipairs(operationTypesNodes) do
			local operation = operationType.operation
			local alreadyDefinedOperationType = definedOperationTypes[operation]

			if existingOperationTypes[operation] then
				context:reportError(
					GraphQLError.new(
						("Type for %s already defined in the schema. It cannot be redefined."):format(
							operation
						),
						operationType
					)
				)
			elseif alreadyDefinedOperationType then
				context:reportError(
					GraphQLError.new(
						("There can be only one %s type in schema."):format(operation),
						{ alreadyDefinedOperationType, operationType }
					)
				)
			else
				definedOperationTypes[operation] = operationType
			end
		end

		return false
	end

	return {
		SchemaDefinition = checkOperationTypes,
		SchemaExtension = checkOperationTypes,
	}
end

return exports