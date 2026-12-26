-- 6 of 6 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent.Parent
local rootWorkspace = srcWorkspace.Parent

local LuauPolyfill = require(rootWorkspace.LuauPolyfill)
local Array = LuauPolyfill.Array

local RegExp = require(rootWorkspace.LuauRegExp)

local graphQLModule = require(rootWorkspace.GraphQL)

local inMemoryTypesModule = require(script.Parent.types)

local utilitiesModule = require(srcWorkspace.utilities)

local isReference = utilitiesModule.isReference

local isField = utilitiesModule.isField
local DeepMerger = utilitiesModule.DeepMerger
local resultKeyNameFromField = utilitiesModule.resultKeyNameFromFieldf
local shouldInclude = utilitiesModule.shouldInclude
local isNonNullObject = utilitiesModule.isNonNullObject

local exports = {}

local hasOwn = require(srcWorkspace.luaUtils.hasOwnProperty)
exports.hasOwn = hasOwn

function exports.getTypenameFromStoreObject(store, objectOrReference)
	if isReference(objectOrReference) then
		return (store:get(objectOrReference.__ref, "__typename"))
	end

	if objectOrReference then
		return objectOrReference.__typename
	end
	return nil
end

local TypeOrFieldNameRegExp = RegExp("^[_a-zA-Z][_0-9a-zA-Z]*", "i")
exports.TypeOrFieldNameRegExp = TypeOrFieldNameRegExp

local storeFieldNameCache = {}

function exports.fieldNameFromStoreName(storeFieldName: string)
	if storeFieldNameCache[storeFieldName] then
		return storeFieldNameCache[storeFieldName]
	end
	local parsedName = string.match(storeFieldName, "^[_a-zA-Z][_0-9a-zA-Z]*") or storeFieldName
	storeFieldNameCache[storeFieldName] = parsedName
	return parsedName
end

local function selectionSetMatchesResult(selectionSet, result, variables)
	if isNonNullObject(result) then
		if Array.isArray(result) then
			return Array.every(result, function(result)
				return selectionSetMatchesResult(selectionSet, result, variables)
			end)
		end
		return Array.every(selectionSet.selections, function(field)
			if isField(field) and shouldInclude(field, variables) then
				local key = resultKeyNameFromField(field)

				return hasOwn(result, key)
					and (
						not field.selectionSet
						or selectionSetMatchesResult(field.selectionSet, result[key], variables)
					)
			end

			return true
		end)
	end

	return false
end
exports.selectionSetMatchesResult = selectionSetMatchesResult

function exports.storeValueIsStoreObject(value)
	return isNonNullObject(value) and not isReference(value) and not Array.isArray(value)
end

function exports.makeProcessedFieldsMerger()
	return DeepMerger.new()
end

return exports