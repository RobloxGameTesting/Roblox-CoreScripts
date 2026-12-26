-- 3 of 4 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local parent = Package.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Map = LuauPolyfill.Map

local isNotNillish = require(Package.luaUtils.isNillish).isNotNillish

local GraphQLError = require(Package.error.GraphQLError).GraphQLError
local definition = require(Package.type.definition)
local isObjectType = definition.isObjectType
local isInterfaceType = definition.isInterfaceType
local isInputObjectType = definition.isInputObjectType

local UniqueFieldDefinitionNamesRule = {}

local hasField

function UniqueFieldDefinitionNamesRule.UniqueFieldDefinitionNamesRule(context)
	local schema = context:getSchema()

	local existingTypeMap = schema and schema:getTypeMap() or Map.new()
	local knownFieldNames = {}

	local function checkFieldUniqueness(_self, node): boolean
		local typeName = node.name.value

		if not knownFieldNames[typeName] then
			knownFieldNames[typeName] = {}
		end

		local fieldNodes = node.fields or {}
		local fieldNames = knownFieldNames[typeName]

		for _, fieldDef in ipairs(fieldNodes) do
			local fieldName = fieldDef.name.value

			if hasField(existingTypeMap:get(typeName), fieldName) then
				context:reportError(
					GraphQLError.new(
						('Field "%s.%s" already exists in the schema. It cannot also be defined in this type extension.'):format(
							typeName,
							fieldName
						),
						fieldDef.name
					)
				)
			elseif fieldNames[fieldName] then
				context:reportError(
					GraphQLError.new(
						('Field "%s.%s" can only be defined once.'):format(typeName, fieldName),
						{ fieldNames[fieldName], fieldDef.name }
					)
				)
			else
				fieldNames[fieldName] = fieldDef.name
			end
		end

		return false
	end

	return {
		InputObjectTypeDefinition = checkFieldUniqueness,
		InputObjectTypeExtension = checkFieldUniqueness,
		InterfaceTypeDefinition = checkFieldUniqueness,
		InterfaceTypeExtension = checkFieldUniqueness,
		ObjectTypeDefinition = checkFieldUniqueness,
		ObjectTypeExtension = checkFieldUniqueness,
	}
end

function hasField(type_, fieldName: string)
	if isObjectType(type_) or isInterfaceType(type_) or isInputObjectType(type_) then
		return isNotNillish(type_:getFields():get(fieldName))
	end
	return false
end

return UniqueFieldDefinitionNamesRule