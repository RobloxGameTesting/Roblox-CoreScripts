-- 8 of 9 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local language = Package.language
local jsutils = Package.jsutils

local instanceOf = require(jsutils.instanceOf)
local keyMap = require(jsutils.keyMap).keyMap
local inspect = require(jsutils.inspect).inspect
local didYouMean = require(jsutils.didYouMean).didYouMean
local suggestionList = require(jsutils.suggestionList).suggestionList
local GraphQLError = require(Package.error.GraphQLError).GraphQLError

local print_ = require(language.printer).print
local definition = require(Package.type.definition)
local isLeafType = definition.isLeafType
local isInputObjectType = definition.isInputObjectType
local isListType = definition.isListType
local isNonNullType = definition.isNonNullType
local isRequiredInputField = definition.isRequiredInputField
local getNullableType = definition.getNullableType
local getNamedType = definition.getNamedType

local ValuesOfCorrectTypeRule = {}

local isValidValueNode

function ValuesOfCorrectTypeRule.ValuesOfCorrectTypeRule(context)
	return {
		ListValue = function(_self, node)
			local type_ = getNullableType(context:getParentInputType())
			if not isListType(type_) then
				isValidValueNode(context, node)
				return false
			end
		end,

		ObjectValue = function(_self, node)
			local type_ = getNamedType(context:getInputType())
			if not isInputObjectType(type_) then
				isValidValueNode(context, node)
				return false
			end

			local fieldNodeMap = keyMap(node.fields, function(p)
				return p.name.value
			end)

			for _, fieldDef in ipairs(type_:getFields():values()) do
				local fieldNode = fieldNodeMap[fieldDef.name]
				if not fieldNode and isRequiredInputField(fieldDef) then
					local typeStr = inspect(fieldDef.type)
					context:reportError(
						GraphQLError.new(
							('Field "%s.%s" of required type "%s" was not provided.'):format(
								type_.name,
								fieldDef.name,
								typeStr
							),
							node
						)
					)
				end
			end
		end,

		ObjectField = function(_self, node)
			local parentType = getNamedType(context:getParentInputType())
			local fieldType = context:getInputType()
			if not fieldType and isInputObjectType(parentType) then
				local suggestions = suggestionList(
					node.name.value,
					parentType:getFields():keys()
				)
				context:reportError(
					GraphQLError.new(
						('Field "%s" is not defined by type "%s".'):format(
							node.name.value,
							parentType.name
						) .. didYouMean(suggestions),
						node
					)
				)
			end
		end,
		NullValue = function(_self, node)
			local type_ = context:getInputType()
			if isNonNullType(type_) then
				context:reportError(
					GraphQLError.new(
						('Expected value of type "%s", found %s.'):format(
							inspect(type_),
							print_(node)
						),
						node
					)
				)
			end
		end,
		EnumValue = function(_, node)
			return isValidValueNode(context, node)
		end,
		IntValue = function(_, node)
			return isValidValueNode(context, node)
		end,
		FloatValue = function(_, node)
			return isValidValueNode(context, node)
		end,
		StringValue = function(_, node)
			return isValidValueNode(context, node)
		end,
		BooleanValue = function(_, node)
			return isValidValueNode(context, node)
		end,
	}
end

function isValidValueNode(context, node)
	local locationType = context:getInputType()
	if not locationType then
		return
	end

	local type_ = getNamedType(locationType)

	if not isLeafType(type_) then
		local typeStr = inspect(locationType)
		context:reportError(
			GraphQLError.new(
				('Expected value of type "%s", found %s.'):format(typeStr, print_(node)),
				node
			)
		)
		return
	end

	xpcall(function()
		local parseResult = type_:parseLiteral(node, nil)

		if parseResult == nil then
			local typeStr = inspect(locationType)

			context:reportError(
				GraphQLError.new(
					('Expected value of type "%s", found %s.'):format(typeStr, print_(node)),
					node
				)
			)
		end
	end, function(error_)
		local typeStr = inspect(locationType)
		if instanceOf(error_, GraphQLError) then
			context:reportError(error_)
		else
			context:reportError(GraphQLError.new(
				('Expected value of type "%s", found %s; '):format(typeStr, print_(node)) .. error_.message,
				node,
				nil,
				nil,
				nil,
				error_
			))
		end
	end)
end

return ValuesOfCorrectTypeRule