-- 1 of 2 functions is the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and takes its names from there; others: the main chunk

local parent = script.Parent.Parent.Parent
local GraphQLError = require(parent.error.GraphQLError).GraphQLError
local language = parent.language
local Kind = require(language.kinds).Kind
local isExecutableDefinitionNode = require(language.predicates).isExecutableDefinitionNode

local ExecutableDefinitionsRule = {}

function ExecutableDefinitionsRule.ExecutableDefinitionsRule(context)
	return {
		Document = function(_self, node): boolean
			for _, definition in ipairs(node.definitions) do
				if not isExecutableDefinitionNode(definition) then
					local defName = (
						definition.kind == Kind.SCHEMA_DEFINITION
						or definition.kind == Kind.SCHEMA_EXTENSION
					)
						and "schema"
						or '"' .. definition.name.value .. '"'

					context:reportError(
						GraphQLError.new(
							("The %s definition is not executable."):format(defName),
							definition
						)
					)
				end
			end
			return false
		end,
	}
end

return ExecutableDefinitionsRule