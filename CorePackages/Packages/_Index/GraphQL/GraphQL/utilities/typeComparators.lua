-- 3 of 4 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local parent = script.Parent.Parent
local parent2 = parent.Parent
local LuauPolyfill = require(parent2.LuauPolyfill)
local Array = LuauPolyfill.Array

local definition = require(parent.type.definition)
local isInterfaceType = definition.isInterfaceType
local isObjectType = definition.isObjectType
local isListType = definition.isListType
local isNonNullType = definition.isNonNullType
local isAbstractType = definition.isAbstractType

local function isEqualType(typeA, typeB)
	if typeA == typeB then
		return true
	end

	if isNonNullType(typeA) and isNonNullType(typeB) then
		return isEqualType(typeA.ofType, typeB.ofType)
	end

	if isListType(typeA) and isListType(typeB) then
		return isEqualType(typeA.ofType, typeB.ofType)
	end

	return false
end

local function isTypeSubTypeOf(schema, maybeSubType, superType)
	if maybeSubType == superType then
		return true
	end

	if isNonNullType(superType) then
		if isNonNullType(maybeSubType) then
			return isTypeSubTypeOf(schema, maybeSubType.ofType, superType.ofType)
		end

		return false
	end

	if isNonNullType(maybeSubType) then
		return isTypeSubTypeOf(schema, maybeSubType.ofType, superType)
	end

	if isListType(superType) then
		if isListType(maybeSubType) then
			return isTypeSubTypeOf(schema, maybeSubType.ofType, superType.ofType)
		end

		return false
	end
	if isListType(maybeSubType) then
		return false
	end

	return isAbstractType(superType)
		and (isInterfaceType(maybeSubType) or isObjectType(maybeSubType))
		and schema:isSubType(superType, maybeSubType)
end

local function doTypesOverlap(schema, typeA, typeB)
	if typeA == typeB then
		return true
	end
	if isAbstractType(typeA) then
		if isAbstractType(typeB) then
			return Array.some(schema:getPossibleTypes(typeA), function(possibleType)
				return schema:isSubType(typeB, possibleType)
			end)
		end

		return schema:isSubType(typeA, typeB)
	end
	if isAbstractType(typeB) then
		return schema:isSubType(typeB, typeA)
	end

	return false
end

return {
	isEqualType = isEqualType,
	isTypeSubTypeOf = isTypeSubTypeOf,
	doTypesOverlap = doTypesOverlap,
}