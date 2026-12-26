-- 6 of 6 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local root = script.Parent.Parent.Parent.Parent
local invariant = require(root.jsutils.invariant).invariant
local GraphQLError = require(root.error.GraphQLError).GraphQLError
local definition = require(root.type.definition)
local getNamedType = definition.getNamedType
local isInputObjectType = definition.isInputObjectType

local exports = {}

function exports.NoDeprecatedCustomRule(context)
	return {
		Field = function(_self, node)
			local fieldDef = context:getFieldDef()
			local deprecationReason = fieldDef and fieldDef.deprecationReason
			if fieldDef and deprecationReason ~= nil then
				local parentType = context:getParentType()
				invariant(parentType ~= nil)
				context:reportError(
					GraphQLError.new(
						("The field %s.%s is deprecated. %s"):format(
							parentType.name,
							fieldDef.name,
							deprecationReason
						),
						node
					)
				)
			end
		end,
		Argument = function(_self, node)
			local argDef = context:getArgument()
			local deprecationReason = argDef and argDef.deprecationReason
			if argDef and deprecationReason ~= nil then
				local directiveDef = context:getDirective()
				if directiveDef ~= nil then
					context:reportError(
						GraphQLError.new(
							('Directive "@%s" argument "%s" is deprecated. %s'):format(
								directiveDef.name,
								argDef.name,
								deprecationReason
							),
							node
						)
					)
				else
					local parentType = context:getParentType()
					local fieldDef = context:getFieldDef()
					invariant(parentType ~= nil and fieldDef ~= nil)
					context:reportError(
						GraphQLError.new(
							('Field "%s.%s" argument "%s" is deprecated. %s'):format(
								parentType.name,
								fieldDef.name,
								argDef.name,
								deprecationReason
							),
							node
						)
					)
				end
			end
		end,
		ObjectField = function(_self, node)
			local inputObjectDef = getNamedType(context:getParentInputType())
			if isInputObjectType(inputObjectDef) then
				local inputFieldDef = inputObjectDef:getFields():get(node.name.value)

				local deprecationReason = inputFieldDef and inputFieldDef.deprecationReason
				if deprecationReason ~= nil then
					context:reportError(
						GraphQLError.new(
							("The input field %s.%s is deprecated. %s"):format(
								inputObjectDef.name,
								inputFieldDef.name,
								deprecationReason
							),
							node
						)
					)
				end
			end
		end,
		EnumValue = function(_self, node)
			local enumValueDef = context:getEnumValue()
			local deprecationReason = enumValueDef and enumValueDef.deprecationReason
			if enumValueDef and deprecationReason ~= nil then
				local enumTypeDef = getNamedType(context:getInputType())
				invariant(enumTypeDef ~= nil)
				context:reportError(
					GraphQLError.new(
						('The enum value "%s.%s" is deprecated. %s'):format(
							enumTypeDef.name,
							enumValueDef.name,
							deprecationReason
						),
						node
					)
				)
			end
		end,
	}
end

return exports