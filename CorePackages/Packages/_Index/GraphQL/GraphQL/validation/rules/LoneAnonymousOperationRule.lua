-- 3 of 4 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent
local LuauPolyfill = require(parent2.LuauPolyfill)
local Array = LuauPolyfill.Array

local GraphQLError = require(parent.error.GraphQLError).GraphQLError
local language = parent.language
local Kind = require(language.kinds).Kind

local LoneAnonymousOperationRule = {}

function LoneAnonymousOperationRule.LoneAnonymousOperationRule(context)
	local operationCount = 0
	return {
		Document = function(_self, node)
			operationCount = #Array.filter(node.definitions, function(definition)
				return definition.kind == Kind.OPERATION_DEFINITION
			end)
		end,
		OperationDefinition = function(_self, node)
			if not node.name and operationCount > 1 then
				context:reportError(
					GraphQLError.new(
						"This anonymous operation must be the only defined operation.",
						node
					)
				)
			end
		end,
	}
end

return LoneAnonymousOperationRule