-- 2 of 2 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local GraphQLError = require(script.Parent.Parent.error.GraphQLError).GraphQLError

local astImport = require(script.Parent.Parent.language.ast)

local definitionImport = require(script.Parent.Parent.type.definition)

local schemaImport = require(script.Parent.Parent.type.schema)

local function getOperationRootType(schema, operation)
	if operation.operation == "query" then
		local queryType = schema:getQueryType()
		if not queryType then
			error(
				GraphQLError.new("Schema does not define the required query root type.", operation)
			)
		end

		return queryType
	end

	if operation.operation == "mutation" then
		local mutationType = schema:getMutationType()
		if not mutationType then
			error(GraphQLError.new("Schema is not configured for mutations.", operation))
		end

		return mutationType
	end

	if operation.operation == "subscription" then
		local subscriptionType = schema:getSubscriptionType()
		if not subscriptionType then
			error(GraphQLError.new("Schema is not configured for subscriptions.", operation))
		end

		return subscriptionType
	end

	error(GraphQLError.new("Can only have query, mutation and subscription operations.", operation))
end

return { getOperationRootType = getOperationRootType }