-- 3 of 3 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local root = script.Parent.Parent.Parent
local GraphQLError = require(root.error.GraphQLError).GraphQLError
local visitorImport = require(root.language.visitor)

local validationContextImport = require(script.Parent.Parent.ValidationContext)

local language = root.language

local ast = require(language.ast)

local exports = {}

function exports.UniqueInputFieldNamesRule(context)
	local knownNameStack = {}
	local knownNames = {}

	return {
		ObjectValue = {
			enter = function()
				table.insert(knownNameStack, knownNames)
				knownNames = {}
			end,
			leave = function()
				knownNames = table.remove(knownNameStack)
			end,
		},
		ObjectField = function(_self, node)
			local fieldName = node.name.value
			if knownNames[fieldName] then
				context:reportError(
					GraphQLError.new(
						('There can be only one input field named "%s".'):format(fieldName),
						{ knownNames[fieldName], node.name }
					)
				)
			else
				knownNames[fieldName] = node.name
			end
		end,
	}
end

return exports