-- 2 of 3 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local parent = Package.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Map = LuauPolyfill.Map

local GraphQLError = require(Package.error.GraphQLError).GraphQLError
local definition = require(Package.type.definition)
local isEnumType = definition.isEnumType

local UniqueEnumValueNamesRule = {}

function UniqueEnumValueNamesRule.UniqueEnumValueNamesRule(context)
	local schema = context:getSchema()

	local existingTypeMap = schema and schema:getTypeMap() or Map.new()
	local knownValueNames = {}

	local function checkValueUniqueness(_self, node): boolean
		local typeName = node.name.value

		if not knownValueNames[typeName] then
			knownValueNames[typeName] = {}
		end

		local valueNodes = node.values or {}
		local valueNames = knownValueNames[typeName]

		for _, valueDef in ipairs(valueNodes) do
			local valueName = valueDef.name.value

			local existingType = existingTypeMap:get(typeName)
			if isEnumType(existingType) and existingType:getValue(valueName) then
				context:reportError(
					GraphQLError.new(
						('Enum value "%s.%s" already exists in the schema. It cannot also be defined in this type extension.'):format(
							typeName,
							valueName
						),
						valueDef.name
					)
				)
			elseif valueNames[valueName] then
				context:reportError(
					GraphQLError.new(
						('Enum value "%s.%s" can only be defined once.'):format(typeName, valueName),
						{ valueNames[valueName], valueDef.name }
					)
				)
			else
				valueNames[valueName] = valueDef.name
			end
		end

		return false
	end

	return {
		EnumTypeDefinition = checkValueUniqueness,
		EnumTypeExtension = checkValueUniqueness,
	}
end

return UniqueEnumValueNamesRule