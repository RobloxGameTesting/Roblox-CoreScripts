-- 3 of 3 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local root = script.Parent.Parent.Parent
local GraphQLError = require(root.error.GraphQLError).GraphQLError

local exports = {}

function exports.UniqueDirectiveNamesRule(context)
	local knownDirectiveNames = {}
	local schema = context:getSchema()

	return {
		DirectiveDefinition = function(_self, node)
			local directiveName = node.name.value

			if schema and schema:getDirective(directiveName) then
				context:reportError(
					GraphQLError.new(
						('Directive "@%s" already exists in the schema. It cannot be redefined.'):format(
							directiveName
						),
						node.name
					)
				)
				return
			end

			if knownDirectiveNames[directiveName] then
				context:reportError(
					GraphQLError.new(
						('There can be only one directive named "@%s".'):format(directiveName),
						{ knownDirectiveNames[directiveName], node.name }
					)
				)
			else
				knownDirectiveNames[directiveName] = node.name
			end

			return false
		end,
	}
end

return exports