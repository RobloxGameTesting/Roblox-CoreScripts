-- 69 of 70 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local parent = Package.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Error = LuauPolyfill.Error
local Map = LuauPolyfill.Map
local Object = LuauPolyfill.Object
local coerceToMap = LuauPolyfill.coerceToMap

local NULL = require(Package.luaUtils.null)

local NaN_KEY = Object.freeze({})
local luaUtils = Package.luaUtils

local isNillish = require(luaUtils.isNillish).isNillish

local jsutils = Package.jsutils
local ObjMap = require(jsutils.ObjMap)

local inspect = require(jsutils.inspect).inspect
local keyMap = require(jsutils.keyMap).keyMap
local toObjMap = require(jsutils.toObjMap).toObjMap
local keyValMap = require(jsutils.keyValMap).keyValMap
local devAssert = require(jsutils.devAssert).devAssert
local instanceOf = require(jsutils.instanceOf)
local didYouMean = require(jsutils.didYouMean).didYouMean
local isObjectLike = require(jsutils.isObjectLike).isObjectLike
local identityFunc = require(jsutils.identityFunc).identityFunc
local suggestionList = require(jsutils.suggestionList).suggestionList
local PromiseOrValue = require(jsutils.PromiseOrValue)

local Path = require(jsutils.Path)

local mapValueOrdered = require(Package.luaUtils.mapValueOrdered).mapValueOrdered

local GraphQLError = require(Package.error.GraphQLError).GraphQLError

local language = Package.language
local Kind = require(language.kinds).Kind
local print_ = require(language.printer).print

local ast = require(Package.language.ast)

local valueFromASTUntyped = require(Package.utilities.valueFromASTUntyped).valueFromASTUntyped

local isScalarType

local isObjectType

local isInterfaceType

local isUnionType

local isEnumType

local isInputObjectType

local isListType

local isNonNullType

local isWrappingType

local isNullableType

local argsToArgsConfig

local defineInputFieldMap
local defineTypes
local isPlainObj
local didYouMeanEnumValue
local defineEnumValues
local fieldsToFieldsConfig
local defineInterfaces
local defineFieldMap

local GraphQLList
local GraphQLNonNull
local GraphQLScalarType = ({})
local GraphQLObjectType = ({})
local GraphQLInterfaceType = ({})
local GraphQLUnionType = ({})
local GraphQLEnumType = ({})
local GraphQLInputObjectType = ({})

local function isType(type_)
	return isScalarType(type_)
		or isObjectType(type_)
		or isInterfaceType(type_)
		or isUnionType(type_)
		or isEnumType(type_)
		or isInputObjectType(type_)
		or isListType(type_)
		or isNonNullType(type_)
end

local function assertType(type_)
	if not isType(type_) then
		error(Error.new(("Expected %s to be a GraphQL type."):format(inspect(type_))))
	end

	return type_
end

function isScalarType(type_)
	return instanceOf(type_, GraphQLScalarType)
end

local function assertScalarType(type_)
	if not isScalarType(type_) then
		error(Error.new(("Expected %s to be a GraphQL Scalar type."):format(inspect(type_))))
	end

	return type_
end

function isObjectType(type_)
	return instanceOf(type_, GraphQLObjectType)
end

local function assertObjectType(type_)
	if not isObjectType(type_) then
		error(Error.new(("Expected %s to be a GraphQL Object type."):format(inspect(type_))))
	end

	return type_
end

function isInterfaceType(type_)
	return instanceOf(type_, GraphQLInterfaceType)
end

local function assertInterfaceType(type_)
	if not isInterfaceType(type_) then
		error(Error.new(("Expected %s to be a GraphQL Interface type."):format(inspect(type_))))
	end

	return type_
end

function isUnionType(type_)
	return instanceOf(type_, GraphQLUnionType)
end

local function assertUnionType(type_)
	if not isUnionType(type_) then
		error(Error.new(("Expected %s to be a GraphQL Union type."):format(inspect(type_))))
	end

	return type_
end

function isEnumType(type_)
	return instanceOf(type_, GraphQLEnumType)
end

local function assertEnumType(type_)
	if not isEnumType(type_) then
		error(Error.new(("Expected %s to be a GraphQL Enum type."):format(inspect(type_))))
	end

	return type_
end

function isInputObjectType(type_)
	return instanceOf(type_, GraphQLInputObjectType)
end

local function assertInputObjectType(type_)
	if not isInputObjectType(type_) then
		error(Error.new(("Expected %s to be a GraphQL Input Object type."):format(inspect(type_))))
	end

	return type_
end

function isListType(p)
	return instanceOf(p, GraphQLList)
end

local function assertListType(type_)
	if not isListType(type_) then
		error(Error.new(("Expected %s to be a GraphQL List type."):format(inspect(type_))))
	end

	return type_
end

function isNonNullType(p)
	return instanceOf(p, GraphQLNonNull)
end

local function assertNonNullType(type_)
	if not isNonNullType(type_) then
		error(Error.new(("Expected %s to be a GraphQL Non-Null type."):format(inspect(type_))))
	end

	return type_
end

local function isInputType(type_)
	return isScalarType(type_)
		or isEnumType(type_)
		or isInputObjectType(type_)
		or isWrappingType(type_) and isInputType(type_.ofType)
end

local function assertInputType(type_)
	if not isInputType(type_) then
		error(Error.new(("Expected %s to be a GraphQL input type."):format(inspect(type_))))
	end

	return type_
end

local function isOutputType(type_)
	return isScalarType(type_)
		or isObjectType(type_)
		or isInterfaceType(type_)
		or isUnionType(type_)
		or isEnumType(type_)
		or isWrappingType(type_) and isOutputType(type_.ofType)
end

local function assertOutputType(type_)
	if not isOutputType(type_) then
		error(Error.new(("Expected %s to be a GraphQL output type."):format(inspect(type_))))
	end

	return type_
end

local function isLeafType(type_)
	return isScalarType(type_) or isEnumType(type_)
end

local function assertLeafType(type_)
	if not isLeafType(type_) then
		error(Error.new(("Expected %s to be a GraphQL leaf type."):format(inspect(type_))))
	end

	return type_
end

local function isCompositeType(type_)
	return isObjectType(type_) or isInterfaceType(type_) or isUnionType(type_)
end

local function assertCompositeType(type_)
	if not isCompositeType(type_) then
		error(Error.new(("Expected %s to be a GraphQL composite type."):format(inspect(type_))))
	end

	return type_
end

local function isAbstractType(type_)
	return isInterfaceType(type_) or isUnionType(type_)
end

local function assertAbstractType(type_)
	if not isAbstractType(type_) then
		error(Error.new(("Expected %s to be a GraphQL abstract type."):format(inspect(type_))))
	end

	return type_
end

GraphQLList = {}

GraphQLList.__index = GraphQLList

function GraphQLList.new(ofType)
	local self = {}

	devAssert(isType(ofType), ("Expected %s to be a GraphQL type."):format(inspect(ofType)))

	self.ofType = ofType

	return setmetatable(self, GraphQLList)
end

function GraphQLList:__tostring()
	return self:toString()
end

function GraphQLList:toString(): string
	return "[" .. tostring(self.ofType) .. "]"
end

function GraphQLList:toJSON()
	return self:toString()
end

GraphQLNonNull = {}

GraphQLNonNull.__index = GraphQLNonNull

function GraphQLNonNull.new(ofType)
	local self = {}
	devAssert(
		isNullableType(ofType),
		("Expected %s to be a GraphQL nullable type."):format(inspect(ofType))
	)

	self.ofType = ofType
	return setmetatable(self, GraphQLNonNull)
end

function GraphQLNonNull:__tostring()
	return self:toString()
end

function GraphQLNonNull:toString(): string
	return tostring(self.ofType) .. "!"
end

function GraphQLNonNull:toJSON()
	return self:toString()
end

function isWrappingType(p)
	return isListType(p) or isNonNullType(p)
end

local function assertWrappingType(type_)
	if not isWrappingType(type_) then
		error(Error.new(("Expected %s to be a GraphQL wrapping type."):format(inspect(type_))))
	end

	return type_
end

function isNullableType(type_)
	return isType(type_) and not isNonNullType(type_)
end

local function assertNullableType(type_)
	if not isNullableType(type_) then
		error(Error.new(("Expected %s to be a GraphQL nullable type."):format(inspect(type_))))
	end

	return type_
end

local function getNullableType(type_)
	if type_ then
		return if isNonNullType(type_) then type_.ofType else type_
	end

	return nil
end

local function isNamedType(type_)
	return isScalarType(type_)
		or isObjectType(type_)
		or isInterfaceType(type_)
		or isUnionType(type_)
		or isEnumType(type_)
		or isInputObjectType(type_)
end

local function assertNamedType(type_)
	if not isNamedType(type_) then
		error(Error.new(("Expected %s to be a GraphQL named type."):format(inspect(type_))))
	end

	return type_
end

local function getNamedType(type_)
	if type_ then
		local unwrappedType = type_

		while isWrappingType(unwrappedType) do
			unwrappedType = unwrappedType.ofType
		end

		return unwrappedType
	end

	return nil
end

local function resolveThunk(thunk) -- 4 equivalent calls inferred from this helper
	return if typeof(thunk) == "function" then thunk() else thunk
end

local function undefineIfEmpty(arr) -- 6 equivalent calls inferred from this helper
	return if arr and #arr > 0 then arr else nil
end

GraphQLScalarType.__index = GraphQLScalarType

function GraphQLScalarType.new(config)
	local self = ({})
	local parseValue = if config.parseValue then config.parseValue else identityFunc

	self.name = config.name
	self.description = config.description
	self.specifiedByUrl = config.specifiedByUrl
	local serialize = if config.serialize then config.serialize else identityFunc

	function self:serialize(...)
		return serialize(...)
	end

	function self:parseValue(...)
		return parseValue(...)
	end
	local parseLiteral = if config.parseLiteral
		then config.parseLiteral
		else function(a, b)
			return parseValue(valueFromASTUntyped(a, b))
		end

	function self:parseLiteral(...)
		return parseLiteral(...)
	end
	self.extensions = if config.extensions then toObjMap(config.extensions) else nil
	self.astNode = config.astNode
	self.extensionASTNodes = undefineIfEmpty(config.extensionASTNodes) -- inferred equivalent call

	devAssert(typeof(config.name) == "string", "Must provide name.")

	devAssert(
		isNillish(config.specifiedByUrl) or typeof(config.specifiedByUrl) == "string",
		('%s must provide "specifiedByUrl" as a string, '):format(self.name)
			.. ("but got: %s."):format(inspect(config.specifiedByUrl))
	)

	devAssert(
		config.serialize == nil or typeof(config.serialize) == "function",
		('%s must provide "serialize" function. If this custom Scalar is also used as an input type, ensure "parseValue" and "parseLiteral" functions are also provided.'):format(self.name)
	)

	if config.parseLiteral then
		devAssert(
			typeof(config.parseValue) == "function" and typeof(config.parseLiteral) == "function",
			('%s must provide both "parseValue" and "parseLiteral" functions.'):format(self.name)
		)
	end

	return setmetatable(self, GraphQLScalarType)
end

function GraphQLScalarType:toConfig()
	return {
		name = self.name,
		description = self.description,
		specifiedByUrl = self.specifiedByUrl,
		serialize = self.serialize,
		parseValue = self.parseValue,
		parseLiteral = self.parseLiteral,
		extensions = self.extensions,
		astNode = self.astNode,
		extensionASTNodes = if self.extensionASTNodes then self.extensionASTNodes else {},
	}
end

function GraphQLScalarType:__tostring()
	return self:toString()
end

function GraphQLScalarType:toString()
	return self.name
end

function GraphQLScalarType:toJSON()
	return self:toString()
end

GraphQLObjectType.__index = GraphQLObjectType

function GraphQLObjectType.new(config)
	local self = {}
	self.name = config.name
	self.description = config.description
	self.isTypeOf = config.isTypeOf
	self.extensions = if config.extensions then toObjMap(config.extensions) else nil
	self.astNode = config.astNode
	self.extensionASTNodes = undefineIfEmpty(config.extensionASTNodes) -- inferred equivalent call

	function self._fields()
		return defineFieldMap(config)
	end
	function self._interfaces()
		return defineInterfaces(config)
	end
	devAssert(typeof(config.name) == "string", "Must provide name.")
	devAssert(
		config.isTypeOf == nil or typeof(config.isTypeOf) == "function",
		('%s must provide "isTypeOf" as a function, but got: %s.'):format(
			self.name,
			inspect(config.isTypeOf)
		)
	)

	return setmetatable(self, GraphQLObjectType)
end

function GraphQLObjectType:getFields()
	if typeof(self._fields) == "function" then
		self._fields = self._fields()
	end
	return self._fields
end

function GraphQLObjectType:getInterfaces()
	if typeof(self._interfaces) == "function" then
		self._interfaces = self._interfaces()
	end
	return self._interfaces
end

function GraphQLObjectType:toConfig()
	return {
		name = self.name,
		description = self.description,
		interfaces = self:getInterfaces(),
		fields = fieldsToFieldsConfig(self:getFields()),
		isTypeOf = self.isTypeOf,
		extensions = self.extensions,
		astNode = self.astNode,
		extensionASTNodes = self.extensionASTNodes or {},
	}
end

function GraphQLObjectType:__tostring()
	return self:toString()
end

function GraphQLObjectType:toString()
	return self.name
end

function GraphQLObjectType:toJSON()
	return self:toString()
end

function defineInterfaces(config)
	local _ref = resolveThunk(config.interfaces) -- inferred equivalent call
	local interfaces = _ref or {}

	devAssert(
		Array.isArray(interfaces),
		("%s interfaces must be an Array or a function which returns an Array."):format(config.name)
	)

	return interfaces
end

function defineFieldMap(config)
	local fieldMap_ = resolveThunk(config.fields) -- inferred equivalent call
	devAssert(
		isPlainObj(fieldMap_) or instanceOf(fieldMap_, Map),
		("%s fields must be an object with field names as keys or a function which returns such an object."):format(config.name)
	)

	local fieldMap = coerceToMap(fieldMap_)

	return mapValueOrdered(fieldMap, function(fieldConfig, fieldName)
		devAssert(
			isPlainObj(fieldConfig),
			("%s.%s field config must be an object."):format(config.name, fieldName)
		)
		devAssert(
			fieldConfig.resolve == nil or typeof(fieldConfig.resolve) == "function",
			("%s.%s field resolver must be a function if "):format(config.name, fieldName)
				.. ("provided, but got: %s."):format(inspect(fieldConfig.resolve))
		)

		local argsConfig = if fieldConfig.args then fieldConfig.args else {}

		devAssert(
			isPlainObj(argsConfig) or instanceOf(argsConfig, Map),
			("%s.%s args must be an object with argument names as keys."):format(
				config.name,
				fieldName
			)
		)

		local args = Array.map(coerceToMap(argsConfig):entries(), function(entries)
			local argName, argConfig = entries[1], entries[2]

			return {
				name = argName,
				description = argConfig.description,
				type = argConfig.type,
				defaultValue = argConfig.defaultValue,
				deprecationReason = argConfig.deprecationReason,
				extensions = if argConfig.extensions then toObjMap(argConfig.extensions) else nil,
				astNode = argConfig.astNode,
			}
		end)

		return {
			name = fieldName,
			description = fieldConfig.description,
			type = fieldConfig.type,
			args = args,
			resolve = fieldConfig.resolve,
			subscribe = fieldConfig.subscribe,
			deprecationReason = fieldConfig.deprecationReason,
			extensions = if fieldConfig.extensions then toObjMap(fieldConfig.extensions) else nil,
			astNode = fieldConfig.astNode,
		}
	end)
end

function isPlainObj(obj)
	return obj ~= NULL and isObjectLike(obj) and (not Array.isArray(obj) or next(obj) == nil)
end

function fieldsToFieldsConfig(fields)
	return mapValueOrdered(fields, function(field)
		return {
			description = field.description,
			type = field.type,
			args = argsToArgsConfig(field.args),
			resolve = field.resolve,
			subscribe = field.subscribe,
			deprecationReason = field.deprecationReason,
			extensions = field.extensions,
			astNode = field.astNode,
		}
	end)
end

function argsToArgsConfig(args)
	return keyValMap(args, function(p)
		return p.name
	end, function(arg)
		return {
			description = arg.description,
			type = arg.type,
			defaultValue = arg.defaultValue,
			deprecationReason = arg.deprecationReason,
			extensions = arg.extensions,
			astNode = arg.astNode,
		}
	end)
end

local function isRequiredArgument(arg)
	return isNonNullType(arg.type) and arg.defaultValue == nil
end

GraphQLInterfaceType.__index = GraphQLInterfaceType

function GraphQLInterfaceType.new(config)
	local self = {}
	self.name = config.name
	self.description = config.description
	self.resolveType = config.resolveType
	self.extensions = if config.extensions then toObjMap(config.extensions) else nil
	self.astNode = config.astNode
	self.extensionASTNodes = undefineIfEmpty(config.extensionASTNodes) -- inferred equivalent call

	function self._fields()
		return defineFieldMap(config)
	end
	function self._interfaces()
		return defineInterfaces(config)
	end
	devAssert(typeof(config.name) == "string", "Must provide name.")
	devAssert(
		config.resolveType == nil or typeof(config.resolveType) == "function",
		('%s must provide "resolveType" as a function, but got: %s.'):format(
			self.name,
			inspect(config.resolveType)
		)
	)

	return setmetatable(self, GraphQLInterfaceType)
end

function GraphQLInterfaceType:getFields()
	if typeof(self._fields) == "function" then
		self._fields = self._fields()
	end
	return self._fields
end

function GraphQLInterfaceType:getInterfaces()
	if typeof(self._interfaces) == "function" then
		self._interfaces = self._interfaces()
	end
	return self._interfaces
end

function GraphQLInterfaceType:toConfig()
	return {
		name = self.name,
		description = self.description,
		interfaces = self:getInterfaces(),
		fields = fieldsToFieldsConfig(self:getFields()),
		resolveType = self.resolveType,
		extensions = self.extensions,
		astNode = self.astNode,
		extensionASTNodes = self.extensionASTNodes or {},
	}
end

function GraphQLInterfaceType:__tostring()
	return self:toString()
end

function GraphQLInterfaceType:toString()
	return self.name
end

function GraphQLInterfaceType:toJSON()
	return self:toString()
end

GraphQLUnionType.__index = GraphQLUnionType

function GraphQLUnionType.new(config)
	local self = {}
	self.name = config.name
	self.description = config.description
	self.resolveType = config.resolveType
	self.extensions = if config.extensions then toObjMap(config.extensions) else nil
	self.astNode = config.astNode
	self.extensionASTNodes = undefineIfEmpty(config.extensionASTNodes) -- inferred equivalent call

	function self._types()
		return defineTypes(config)
	end
	devAssert(typeof(config.name) == "string", "Must provide name.")
	devAssert(
		config.resolveType == nil or typeof(config.resolveType) == "function",
		('%s must provide "resolveType" as a function, but got: %s.'):format(
			self.name,
			inspect(config.resolveType)
		)
	)

	return setmetatable(self, GraphQLUnionType)
end

function GraphQLUnionType:getTypes()
	if typeof(self._types) == "function" then
		self._types = self._types()
	end
	return self._types
end

function GraphQLUnionType:toConfig()
	return {
		name = self.name,
		description = self.description,
		types = self:getTypes(),
		resolveType = self.resolveType,
		extensions = self.extensions,
		astNode = self.astNode,
		extensionASTNodes = self.extensionASTNodes or {},
	}
end

function GraphQLUnionType:__tostring()
	return self:toString()
end

function GraphQLUnionType:toString()
	return self.name
end

function GraphQLUnionType:toJSON()
	return self:toString()
end

function defineTypes(config)
	local types = resolveThunk(config.types) -- inferred equivalent call
	devAssert(
		Array.isArray(types),
		("Must provide Array of types or a function which returns such an array for Union %s."):format(
			config.name
		)
	)

	return types
end

GraphQLEnumType.__index = GraphQLEnumType

function GraphQLEnumType.new(config)
	local self = {}
	self.name = config.name
	self.description = config.description
	self.extensions = if config.extensions then toObjMap(config.extensions) else nil
	self.astNode = config.astNode
	self.extensionASTNodes = undefineIfEmpty(config.extensionASTNodes) -- inferred equivalent call

	self._values = defineEnumValues(self.name, config.values)
	self._valueLookup = {}

	Array.forEach(self._values, function(enumValue)
		if enumValue.value == enumValue.value then
			self._valueLookup[enumValue.value] = enumValue
		else
			self._valueLookup[NaN_KEY] = enumValue
		end
	end)
	self._nameLookup = keyMap(self._values, function(p)
		return p.name
	end)

	devAssert(typeof(config.name) == "string", "Must provide name.")

	return setmetatable(self, GraphQLEnumType)
end

function GraphQLEnumType:getValues()
	return self._values
end

function GraphQLEnumType:getValue(key: string)
	return self._nameLookup[key]
end

function GraphQLEnumType:serialize(outputValue)
	local enumValue
	if outputValue == outputValue then
		enumValue = self._valueLookup[outputValue]
	else
		enumValue = self._valueLookup[NaN_KEY]
	end

	if enumValue == nil then
		error(
			GraphQLError.new(
				('Enum "%s" cannot represent value: %s'):format(self.name, inspect(outputValue))
			)
		)
	end
	return enumValue.name
end

function GraphQLEnumType:parseValue(inputValue)
	if typeof(inputValue) ~= "string" then
		local valueStr = inspect(inputValue)
		error(
			GraphQLError.new(
				('Enum "%s" cannot represent non-string value: %s.' .. didYouMeanEnumValue(
					self,
					valueStr
				)):format(self.name, valueStr)
			)
		)
	end

	local enumValue = self:getValue(inputValue)
	if enumValue == nil then
		error(
			GraphQLError.new(
				('Value "%s" does not exist in "%s" enum.'):format(inputValue, self.name)
					.. didYouMeanEnumValue(self, inputValue)
			)
		)
	end
	return enumValue.value
end

function GraphQLEnumType:parseLiteral(valueNode, _variables)
	if valueNode.kind ~= Kind.ENUM then
		local valueStr = print_(valueNode)
		error(
			GraphQLError.new(
				('Enum "%s" cannot represent non-enum value: %s.'):format(self.name, valueStr)
					.. didYouMeanEnumValue(self, valueStr),
				valueNode
			)
		)
	end

	local enumValue = self:getValue(valueNode.value)
	if enumValue == nil then
		local valueStr = print_(valueNode)
		error(
			GraphQLError.new(
				('Value "%s" does not exist in "%s" enum.'):format(valueStr, self.name)
					.. didYouMeanEnumValue(self, valueStr),
				valueNode
			)
		)
	end
	return enumValue.value
end

function GraphQLEnumType:toConfig()
	local values = keyValMap(self:getValues(), function(p)
		return p.name
	end, function(value)
		return {
			description = value.description,
			value = value.value,
			deprecationReason = value.deprecationReason,
			extensions = value.extensions,
			astNode = value.astNode,
		}
	end)

	return {
		name = self.name,
		description = self.description,
		values = values,
		extensions = self.extensions,
		astNode = self.astNode,
		extensionASTNodes = self.extensionASTNodes or {},
	}
end

function GraphQLEnumType:__tostring()
	return self:toString()
end

function GraphQLEnumType:toString()
	return self.name
end

function GraphQLEnumType:toJSON()
	return self:toString()
end

function didYouMeanEnumValue(enumType, unknownValueStr: string)
	local allNames = Array.map(enumType:getValues(), function(value)
		return value.name
	end)
	local suggestedValues = suggestionList(unknownValueStr, allNames)

	return didYouMean("the enum value", suggestedValues)
end

function defineEnumValues(typeName: string, valueMap)
	devAssert(
		isPlainObj(valueMap) or instanceOf(valueMap, Map),
		("%s values must be an object with value names as keys."):format(tostring(typeName))
	)

	local mapEntries = coerceToMap(valueMap):entries()

	return Array.map(mapEntries, function(entries)
		local valueName, valueConfig = entries[1], entries[2]

		devAssert(
			isPlainObj(valueConfig),
			('%s.%s must refer to an object with a "value" key '):format(
				tostring(typeName),
				tostring(valueName)
			) .. ("representing an internal value but got: %s."):format(inspect(valueConfig))
		)

		return {
			name = tostring(valueName),
			description = valueConfig.description,
			value = if valueConfig.value ~= nil then valueConfig.value else valueName,
			deprecationReason = valueConfig.deprecationReason,
			extensions = if valueConfig.extensions then toObjMap(valueConfig.extensions) else nil,
			astNode = valueConfig.astNode,
		}
	end)
end

GraphQLInputObjectType.__index = GraphQLInputObjectType

function GraphQLInputObjectType.new(config)
	local self = {}
	self.name = config.name
	self.description = config.description
	self.extensions = if config.extensions then toObjMap(config.extensions) else nil
	self.astNode = config.astNode
	self.extensionASTNodes = undefineIfEmpty(config.extensionASTNodes) -- inferred equivalent call

	function self._fields()
		return defineInputFieldMap(config)
	end
	devAssert(typeof(config.name) == "string", "Must provide name.")
	return setmetatable(self, GraphQLInputObjectType)
end

function GraphQLInputObjectType:getFields()
	if typeof(self._fields) == "function" then
		self._fields = self._fields()
	end
	return self._fields
end

function GraphQLInputObjectType:toConfig()
	local fields = mapValueOrdered(self:getFields(), function(field)
		return {
			description = field.description,
			type = field.type,
			defaultValue = field.defaultValue,
			extensions = field.extensions,
			astNode = field.astNode,
		}
	end)

	return {
		name = self.name,
		description = self.description,
		fields = fields,
		extensions = self.extensions,
		astNode = self.astNode,
		extensionASTNodes = self.extensionASTNodes or {},
	}
end

function GraphQLInputObjectType:__tostring()
	return self:toString()
end

function GraphQLInputObjectType:toString()
	return self.name
end

function GraphQLInputObjectType:toJSON()
	return self:toString()
end

function defineInputFieldMap(config)
	local fieldMap_ = resolveThunk(config.fields) -- inferred equivalent call
	devAssert(
		isPlainObj(fieldMap_) or instanceOf(fieldMap_, Map),
		("%s fields must be an object with field names as keys or a function which returns such an object."):format(config.name)
	)

	local fieldMap = coerceToMap(fieldMap_)

	return mapValueOrdered(fieldMap, function(fieldConfig, fieldName)
		devAssert(
			fieldConfig.resolve == nil,
			("%s.%s field has a resolve property, but Input Types cannot define resolvers."):format(
				config.name,
				fieldName
			)
		)

		return {
			name = fieldName,
			description = fieldConfig.description,
			type = fieldConfig.type,
			defaultValue = fieldConfig.defaultValue,
			deprecationReason = fieldConfig.deprecationReason,
			extensions = if fieldConfig.extensions then toObjMap(fieldConfig.extensions) else nil,
			astNode = fieldConfig.astNode,
		}
	end)
end

local function isRequiredInputField(field)
	return isNonNullType(field.type) and field.defaultValue == nil
end

local class = {}

function class.new()
	return {}
end

return {
	GraphQLList = GraphQLList,
	GraphQLNonNull = GraphQLNonNull,
	GraphQLScalarType = GraphQLScalarType,
	GraphQLObjectType = GraphQLObjectType,
	GraphQLInterfaceType = GraphQLInterfaceType,
	GraphQLUnionType = GraphQLUnionType,
	GraphQLEnumType = GraphQLEnumType,
	GraphQLInputObjectType = GraphQLInputObjectType,
	isType = isType,
	assertType = assertType,
	isScalarType = isScalarType,
	assertScalarType = assertScalarType,
	isObjectType = isObjectType,
	assertObjectType = assertObjectType,
	isInterfaceType = isInterfaceType,
	assertInterfaceType = assertInterfaceType,
	isUnionType = isUnionType,
	assertUnionType = assertUnionType,
	isEnumType = isEnumType,
	assertEnumType = assertEnumType,
	isInputObjectType = isInputObjectType,
	assertInputObjectType = assertInputObjectType,
	isListType = isListType,
	assertListType = assertListType,
	isNonNullType = isNonNullType,
	assertNonNullType = assertNonNullType,
	isInputType = isInputType,
	assertInputType = assertInputType,
	isOutputType = isOutputType,
	assertOutputType = assertOutputType,
	isLeafType = isLeafType,
	assertLeafType = assertLeafType,
	isCompositeType = isCompositeType,
	assertCompositeType = assertCompositeType,
	isAbstractType = isAbstractType,
	assertAbstractType = assertAbstractType,
	isWrappingType = isWrappingType,
	assertWrappingType = assertWrappingType,
	isNullableType = isNullableType,
	assertNullableType = assertNullableType,
	getNullableType = getNullableType,
	isNamedType = isNamedType,
	assertNamedType = assertNamedType,
	getNamedType = getNamedType,
	argsToArgsConfig = argsToArgsConfig,
	isRequiredArgument = isRequiredArgument,
	isRequiredInputField = isRequiredInputField,
	NULL = NULL,
}