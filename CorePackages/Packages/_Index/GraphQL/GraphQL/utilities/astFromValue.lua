-- 1 of 2 functions is the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and takes its names from there; others: the main chunk

local Package = script.Parent.Parent
local parent = Package.Parent
local luaUtils = Package.luaUtils
local LuauPolyfill = require(parent.LuauPolyfill)
local Error = LuauPolyfill.Error
local Number = LuauPolyfill.Number
local RegExp = require(parent.RegExp)

local inspect = require(Package.jsutils.inspect).inspect
local invariant = require(Package.jsutils.invariant).invariant
local isObjectLike = require(Package.jsutils.isObjectLike).isObjectLike
local isIteratableObject = require(Package.jsutils.isIteratableObject).isIteratableObject

local ast = require(Package.language.ast)

local Kind = require(Package.language.kinds).Kind

local scalars = require(Package.type.scalars)
local GraphQLID = scalars.GraphQLID
local definition = require(Package.type.definition)
local isLeafType = definition.isLeafType
local isEnumType = definition.isEnumType
local isInputObjectType = definition.isInputObjectType
local isListType = definition.isListType
local isNonNullType = definition.isNonNullType

local NULL = require(luaUtils.null)
local luaUtilsIsNillish = require(luaUtils.isNillish)
local isNillish = luaUtilsIsNillish.isNillish
local isNotNillish = luaUtilsIsNillish.isNotNillish

local integerStringRegExp

local function astFromValue(value, type_)
	if isNonNullType(type_) then
		local astValue = astFromValue(value, type_.ofType)

		if (astValue ~= nil and astValue ~= NULL and astValue.kind) == Kind.NULL then
			return NULL
		end

		return astValue
	end

	if value == NULL then
		return { kind = Kind.NULL }
	elseif value == nil then
		return NULL
	end

	if isListType(type_) then
		local itemType = type_.ofType

		if isIteratableObject(value) then
			local valuesNodes = {}

			for _, item in pairs(value) do
				local itemNode = astFromValue(item, itemType)

				if isNotNillish(itemNode) then
					table.insert(valuesNodes, itemNode)
				end
			end

			return {
				kind = Kind.LIST,
				values = valuesNodes,
			}
		end

		return astFromValue(value, itemType)
	end

	if isInputObjectType(type_) then
		if not isObjectLike(value) then
			return NULL
		end

		local fieldNodes = {}

		for _, field in ipairs(type_:getFields():values()) do
			local fieldValue = astFromValue(value[field.name], field.type)

			if isNotNillish(fieldValue) then
				table.insert(fieldNodes, {
					kind = Kind.OBJECT_FIELD,
					name = {
						kind = Kind.NAME,
						value = field.name,
					},
					value = fieldValue,
				})
			end
		end

		return {
			kind = Kind.OBJECT,
			fields = fieldNodes,
		}
	end

	if isLeafType(type_) then
		local serialized = type_:serialize(value)
		if isNillish(serialized) then
			return NULL
		end

		if typeof(serialized) == "boolean" then
			return {
				kind = Kind.BOOLEAN,
				value = serialized,
			}
		end

		if typeof(serialized) == "number" and Number.isFinite(serialized) then
			local stringNum = tostring(serialized)

			if integerStringRegExp:test(stringNum) then
				return {
					kind = Kind.INT,
					value = stringNum,
				}
			end
			return {
				kind = Kind.FLOAT,
				value = stringNum,
			}
		end
		if typeof(serialized) == "string" then
			if isEnumType(type_) then
				return {
					kind = Kind.ENUM,
					value = serialized,
				}
			end

			if type_ == GraphQLID and integerStringRegExp:test(serialized) then
				return {
					kind = Kind.INT,
					value = serialized,
				}
			end

			return {
				kind = Kind.STRING,
				value = serialized,
			}
		end

		error(Error.new(("Cannot convert value to AST: %s."):format(inspect(serialized))))
	end

	invariant(false, "Unexpected input type: " .. inspect(type_))
end

integerStringRegExp = RegExp("^-?(?:0|[1-9][0-9]*)$")

return {
	astFromValue = astFromValue,
	NULL = NULL,
}