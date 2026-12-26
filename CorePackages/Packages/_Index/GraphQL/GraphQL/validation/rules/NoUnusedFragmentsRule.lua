-- 5 of 5 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local root = script.Parent.Parent.Parent
local GraphQLError = require(root.error.GraphQLError).GraphQLError

local exports = {}

function exports.NoUnusedFragmentsRule(context)
	local operationDefs = {}
	local fragmentDefs = {}

	return {
		OperationDefinition = function(_self, node): boolean
			table.insert(operationDefs, node)
			return false
		end,
		FragmentDefinition = function(_self, node): boolean
			table.insert(fragmentDefs, node)
			return false
		end,
		Document = {
			leave = function()
				local fragmentNameUsed = {}
				for _, operation in ipairs(operationDefs) do
					for _, fragment in ipairs(context:getRecursivelyReferencedFragments(operation)) do
						fragmentNameUsed[fragment.name.value] = true
					end
				end

				for _, fragmentDef in ipairs(fragmentDefs) do
					local fragName = fragmentDef.name.value
					if fragmentNameUsed[fragName] ~= true then
						context:reportError(
							GraphQLError.new(
								('Fragment "%s" is never used.'):format(fragName),
								fragmentDef
							)
						)
					end
				end
			end,
		},
	}
end

return exports