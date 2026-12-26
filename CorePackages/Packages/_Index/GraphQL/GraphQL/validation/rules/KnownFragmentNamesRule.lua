-- 2 of 2 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local root = script.Parent.Parent.Parent
local GraphQLError = require(root.error.GraphQLError).GraphQLError

local exports = {}

function exports.KnownFragmentNamesRule(context)
	return {
		FragmentSpread = function(_self, node)
			local fragmentName = node.name.value
			local fragment = context:getFragment(fragmentName)
			if not fragment then
				context:reportError(
					GraphQLError.new(('Unknown fragment "%s".'):format(fragmentName), node.name)
				)
			end
		end,
	}
end

return exports