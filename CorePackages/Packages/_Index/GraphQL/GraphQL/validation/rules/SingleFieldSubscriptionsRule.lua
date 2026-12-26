-- 1 of 2 functions is the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and takes its names from there; others: the main chunk

local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent
local LuauPolyfill = require(parent2.LuauPolyfill)
local Array = LuauPolyfill.Array

local GraphQLError = require(parent.error.GraphQLError).GraphQLError

local SingleFieldSubscriptionsRule = {}

function SingleFieldSubscriptionsRule.SingleFieldSubscriptionsRule(context)
	return {
		OperationDefinition = function(_self, node)
			if node.operation == "subscription" and #node.selectionSet.selections ~= 1 then
				context:reportError(
					GraphQLError.new(
						node.name and ('Subscription "%s" must select only one top level field.'):format(
							node.name.value
						) or "Anonymous Subscription must select only one top level field.",
						Array.slice(node.selectionSet.selections, 2)
					)
				)
			end
		end,
	}
end

return SingleFieldSubscriptionsRule