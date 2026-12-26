-- 1 of 2 functions is the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and takes its names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local jsutils = Package.jsutils
local inspect = require(jsutils.inspect).inspect
local GraphQLError = require(Package.error.GraphQLError).GraphQLError
local definition = require(Package.type.definition)
local getNamedType = definition.getNamedType
local isLeafType = definition.isLeafType

local ScalarLeafsRule = {}

function ScalarLeafsRule.ScalarLeafsRule(context)
	return {
		Field = function(_self, node)
			local type_ = context:getType()
			local selectionSet = node.selectionSet
			if type_ then
				if isLeafType(getNamedType(type_)) then
					if selectionSet then
						local fieldName = node.name.value
						local typeStr = inspect(type_)
						context:reportError(
							GraphQLError.new(
								('Field "%s" must not have a selection since type "%s" has no subfields.'):format(
									fieldName,
									typeStr
								),
								selectionSet
							)
						)
					end
				elseif not selectionSet then
					local fieldName = node.name.value
					local typeStr = inspect(type_)
					context:reportError(
						GraphQLError.new(
							('Field "%s" of type "%s" must have a selection of subfields. Did you mean "%s { ... }"?'):format(
								fieldName,
								typeStr,
								fieldName
							),
							node
						)
					)
				end
			end
		end,
	}
end

return ScalarLeafsRule