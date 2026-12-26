-- 3 of 3 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local root = script.Parent.Parent.Parent
local GraphQLError = require(root.error.GraphQLError).GraphQLError

local exports = {}

function exports.UniqueFragmentNamesRule(context)
	local knownFragmentNames = {}

	return {
		OperationDefinition = function(): boolean
			return false
		end,
		FragmentDefinition = function(_self, node): boolean
			local fragmentName = node.name.value
			if knownFragmentNames[fragmentName] then
				context:reportError(
					GraphQLError.new(
						('There can be only one fragment named "%s".'):format(fragmentName),
						{ knownFragmentNames[fragmentName], node.name }
					)
				)
			else
				knownFragmentNames[fragmentName] = node.name
			end

			return false
		end,
	}
end

return exports