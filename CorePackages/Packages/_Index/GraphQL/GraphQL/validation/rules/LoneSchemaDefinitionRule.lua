-- 3 of 3 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent.Parent

local GraphQLError = require(srcWorkspace.error.GraphQLError).GraphQLError

local isNillishModule = require(srcWorkspace.luaUtils.isNillish)
local isNillish = isNillishModule.isNillish
local isNotNillish = isNillishModule.isNotNillish

local exports = {}

function exports.LoneSchemaDefinitionRule(context)
	local oldSchema = context:getSchema()
	local alreadyDefined
	if oldSchema then
		alreadyDefined = oldSchema.astNode
		if isNillish(alreadyDefined) then
			alreadyDefined = oldSchema:getQueryType()
		end
		if isNillish(alreadyDefined) then
			alreadyDefined = oldSchema:getMutationType()
		end
		if isNillish(alreadyDefined) then
			alreadyDefined = oldSchema:getSubscriptionType()
		end
	end

	local schemaDefinitionsCount = 0
	return {
		SchemaDefinition = function(_self, node)
			if isNotNillish(alreadyDefined) then
				context:reportError(
					GraphQLError.new("Cannot define a new schema within a schema extension.", node)
				)
				return
			end

			if schemaDefinitionsCount > 0 then
				context:reportError(
					GraphQLError.new("Must provide only one schema definition.", node)
				)
			end
			schemaDefinitionsCount += 1
		end,
	}
end

return exports