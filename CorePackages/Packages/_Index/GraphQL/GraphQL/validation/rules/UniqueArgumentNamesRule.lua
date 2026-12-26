-- 3 of 3 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local root = script.Parent.Parent.Parent
local GraphQLError = require(root.error.GraphQLError).GraphQLError

local exports = {}

function exports.UniqueArgumentNamesRule(context)
	local knownArgNames = {}

	return {
		Field = function()
			knownArgNames = {}
		end,
		Directive = function()
			knownArgNames = {}
		end,
		Argument = function(_self, node): boolean
			local argName = node.name.value
			if knownArgNames[argName] then
				context:reportError(
					GraphQLError.new(
						('There can be only one argument named "%s".'):format(argName),
						{ knownArgNames[argName], node.name }
					)
				)
			else
				knownArgNames[argName] = node.name
			end
			return false
		end,
	}
end

return exports