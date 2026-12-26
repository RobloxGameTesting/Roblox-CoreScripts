-- 4 of 5 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local parent = Package.Parent
local jsutils = Package.jsutils
local luaUtils = Package.luaUtils

local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array

local Object = LuauPolyfill.Object

local inspect = require(jsutils.inspect).inspect
local invariant = require(jsutils.invariant).invariant
local didYouMean = require(jsutils.didYouMean).didYouMean
local isObjectLike = require(jsutils.isObjectLike).isObjectLike
local suggestionList = require(jsutils.suggestionList).suggestionList
local printPathArray = require(jsutils.printPathArray).printPathArray
local Path = require(jsutils.Path)
local addPath = Path.addPath

local instanceOf = require(jsutils.instanceOf)
local NULL = require(luaUtils.null)
local luaUtilsIsNillish = require(luaUtils.isNillish)
local isNillish = luaUtilsIsNillish.isNillish
local isNotNillish = luaUtilsIsNillish.isNotNillish

local pathToArray = require(jsutils.Path).pathToArray
local isIteratableObject = require(jsutils.isIteratableObject).isIteratableObject
local ErrorGraphQLError = require(Package.error.GraphQLError)
local GraphQLError = ErrorGraphQLError.GraphQLError

local definition = require(Package.type.definition)

local isLeafType = definition.isLeafType
local isInputObjectType = definition.isInputObjectType
local isListType = definition.isListType
local isNonNullType = definition.isNonNullType

local coerceInputValueImpl
local defaultOnError

local function coerceInputValue(inputValue, type_, onError_)
	local onError = onError_ or defaultOnError
	return coerceInputValueImpl(inputValue, type_, onError)
end

function defaultOnError(path, invalidValue, error_)
	local errorPrefix = "Invalid value " .. inspect(invalidValue)
	if #path > 0 then
		errorPrefix ..= ' at "value' .. printPathArray(path) .. '"'
	end
	error_.message = errorPrefix .. ": " .. error_.message
	error(error_)
end

function coerceInputValueImpl(inputValue, type_, onError, path)
	if isNonNullType(type_) then
		if isNotNillish(inputValue) then
			return coerceInputValueImpl(inputValue, type_.ofType, onError, path)
		end
		onError(
			pathToArray(path),
			inputValue,
			GraphQLError.new(
				'Expected non-nullable type "' .. inspect(type_) .. '" not to be null.'
			)
		)
		return
	end

	if isNillish(inputValue) then
		return NULL
	end

	if isListType(type_) then
		local itemType = type_.ofType
		if isIteratableObject(inputValue) then
			return Array.from(inputValue, function(itemValue, index)
				local itemPath = addPath(path, index, nil)
				return coerceInputValueImpl(itemValue, itemType, onError, itemPath)
			end)
		end

		return { coerceInputValueImpl(inputValue, itemType, onError, path) }
	end

	if isInputObjectType(type_) then
		if not isObjectLike(inputValue) then
			onError(
				pathToArray(path),
				inputValue,
				GraphQLError.new('Expected type "' .. type_.name .. '" to be an object.')
			)
			return
		end

		local coercedValue = {}

		local fieldDefs = type_:getFields()

		for _, field in ipairs(fieldDefs:values()) do
			local fieldValue = inputValue[field.name]
			if fieldValue == nil then
				if field.defaultValue ~= nil then
					coercedValue[field.name] = field.defaultValue
				elseif isNonNullType(field.type) then
					local typeStr = inspect(field.type)
					onError(
						pathToArray(path),
						inputValue,
						GraphQLError.new(
							'Field "' .. field.name .. '" of required type "' .. typeStr .. '" was not provided.'
						)
					)
				end
			else
				coercedValue[field.name] = coerceInputValueImpl(
					fieldValue,
					field.type,
					onError,
					addPath(path, field.name, type_.name)
				)
			end
		end

		for _, fieldName in ipairs(Object.keys(inputValue)) do
			if not fieldDefs:get(fieldName) then
				local suggestions = suggestionList(fieldName, type_:getFields():keys())
				onError(
					pathToArray(path),
					inputValue,
					GraphQLError.new(
						('Field "%s" is not defined by type "%s".%s'):format(
							fieldName,
							type_.name,
							didYouMean(suggestions)
						)
					)
				)
			end
		end
		return coercedValue
	end

	if isLeafType(type_) then
		local ok, result = pcall(type_.parseValue, type_, inputValue)

		if not ok then
			if instanceOf(result, GraphQLError) then
				onError(pathToArray(path), inputValue, result)
			else
				onError(
					pathToArray(path),
					inputValue,
					GraphQLError.new(
						'Expected type "' .. type_.name .. '". ' .. result.message,
						nil,
						nil,
						nil,
						nil,
						result
					)
				)
			end
			return
		end

		if result == nil then
			onError(
				pathToArray(path),
				inputValue,
				GraphQLError.new(('Expected type "%s".'):format(type_.name))
			)
		end
		return result
	end

	invariant(false, "Unexpected input type: " .. inspect(type_))
end

return { coerceInputValue = coerceInputValue }