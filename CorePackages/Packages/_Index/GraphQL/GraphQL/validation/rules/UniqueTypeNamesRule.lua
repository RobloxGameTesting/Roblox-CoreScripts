-- 3 of 3 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local root = script.Parent.Parent.Parent
local GraphQLError = require(root.error.GraphQLError).GraphQLError

local exports = {}

function exports.UniqueTypeNamesRule(context)
	local knownTypeNames = {}
	local schema = context:getSchema()

	local function checkTypeName(_self, node)
		local typeName = node.name.value

		if schema and schema:getType(typeName) then
			context:reportError(
				GraphQLError.new(
					('Type "%s" already exists in the schema. It cannot also be defined in this type definition.'):format(typeName),
					node.name
				)
			)
			return
		end

		if knownTypeNames[typeName] then
			context:reportError(
				GraphQLError.new(
					('There can be only one type named "%s".'):format(typeName),
					{ knownTypeNames[typeName], node.name }
				)
			)
		else
			knownTypeNames[typeName] = node.name
		end

		return false
	end

	return {
		ScalarTypeDefinition = checkTypeName,
		ObjectTypeDefinition = checkTypeName,
		InterfaceTypeDefinition = checkTypeName,
		UnionTypeDefinition = checkTypeName,
		EnumTypeDefinition = checkTypeName,
		InputObjectTypeDefinition = checkTypeName,
	}
end

return exports