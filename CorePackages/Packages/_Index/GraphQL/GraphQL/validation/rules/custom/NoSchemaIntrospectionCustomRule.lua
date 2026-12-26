-- 1 of 2 functions is the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and takes its names from there; others: the main chunk

local Package = script.Parent.Parent.Parent.Parent
local GraphQLError = require(Package.error.GraphQLError).GraphQLError
local definition = require(Package.type.definition)
local getNamedType = definition.getNamedType
local isIntrospectionType = require(Package.type.introspection).isIntrospectionType

local NoSchemaIntrospectionCustomRule = {}

function NoSchemaIntrospectionCustomRule.NoSchemaIntrospectionCustomRule(context)
	return {
		Field = function(_self, node)
			local type_ = getNamedType(context:getType())
			if type_ and isIntrospectionType(type_) then
				context:reportError(
					GraphQLError.new(
						('GraphQL introspection has been disabled, but the requested query contained the field "%s".'):format(node.name.value),
						node
					)
				)
			end
		end,
	}
end

return NoSchemaIntrospectionCustomRule