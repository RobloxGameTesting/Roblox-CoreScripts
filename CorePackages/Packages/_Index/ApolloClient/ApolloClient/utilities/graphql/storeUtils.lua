-- 19 of 20 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object

local HttpService = game:GetService("HttpService")

local StoreUtils = {}

local getStoreKeyName
local stringify
local isField

local types = require(script.Parent.types)
local GraphQL = require(parent.GraphQL)

local InvariantError = require(Package.jsutils.invariant).InvariantError
local isNonNullObject = require(script.Parent.Parent.common.objects).isNonNullObject
local fragments = require(script.Parent.fragments)
local objectKeysForEach = require(Package.luaUtils.objectKeysForEach)

local getFragmentFromSelection = fragments.getFragmentFromSelection

function StoreUtils.makeReference(ref: string)
	return { __ref = tostring(ref) }
end

function StoreUtils.isReference(obj): boolean
	return type(obj) == "table" and type(obj.__ref) == "string"
end

function StoreUtils.isDocumentNode(value)
	return isNonNullObject(value) and value.kind == "Document" and Array.isArray(value.definitions)
end

local function isStringValue(value): boolean -- 1 equivalent call inferred from this helper
	return value.kind == "StringValue"
end

local function isBooleanValue(value): boolean -- 1 equivalent call inferred from this helper
	return value.kind == "BooleanValue"
end

local function isIntValue(value): boolean -- 1 equivalent call inferred from this helper
	return value.kind == "IntValue"
end

local function isFloatValue(value): boolean -- 1 equivalent call inferred from this helper
	return value.kind == "FloatValue"
end

local function isVariable(value): boolean -- 1 equivalent call inferred from this helper
	return value.kind == "Variable"
end

local function isObjectValue(value): boolean -- 1 equivalent call inferred from this helper
	return value.kind == "ObjectValue"
end

local function isListValue(value): boolean -- 1 equivalent call inferred from this helper
	return value.kind == "ListValue"
end

local function isEnumValue(value): boolean -- 1 equivalent call inferred from this helper
	return value.kind == "EnumValue"
end

local function isNullValue(value): boolean -- 1 equivalent call inferred from this helper
	return value.kind == "NullValue"
end

local function valueToObjectRepresentation(argObj, name, value, variables)
	if isIntValue(value) or isFloatValue(value) then -- inferred equivalent call
		argObj[name.value] = tonumber(value.value)
	elseif isBooleanValue(value) or isStringValue(value) then -- inferred equivalent call
		argObj[name.value] = value.value
	elseif isObjectValue(value) then -- inferred equivalent call
		local nestedArgObj = {}
		Array.map(value.fields, function(obj)
			valueToObjectRepresentation(nestedArgObj, obj.name, obj.value, variables)
			return nil
		end)
		argObj[name.value] = nestedArgObj
	elseif isVariable(value) then -- inferred equivalent call
		local variableValue = (variables or {})[value.name.value]

		argObj[name.value] = variableValue
	elseif isListValue(value) then -- inferred equivalent call
		argObj[name.value] = Array.map(value.values, function(listValue)
			local nestedArgArrayObj = {}
			valueToObjectRepresentation(nestedArgArrayObj, name, listValue, variables)
			return nestedArgArrayObj[name.value]
		end)
	elseif isEnumValue(value) then -- inferred equivalent call
		argObj[name.value] = value.value
	elseif isNullValue(value) then -- inferred equivalent call
		argObj[name.value] = nil
	else
		error(
			InvariantError.new(
				tostring(('The inline argument "%s" of kind "%s"'):format(name.value, value.kind))
					.. "is not supported. Use variables instead of inline arguments to "
					.. "overcome this limitation."
			)
		)
	end
end
StoreUtils.valueToObjectRepresentation = valueToObjectRepresentation

function StoreUtils.storeKeyNameFromField(field, variables)
	local directivesObj
	if field.directives then
		directivesObj = {}
		Array.forEach(field.directives, function(directive)
			directivesObj[directive.name.value] = {}

			if directive.arguments then
				Array.forEach(directive.arguments, function(ref)
					local name, value = ref.name, ref.value
					valueToObjectRepresentation(directivesObj[directive.name.value], name, value, variables)
				end)
			end
		end)
	end

	local argObj
	if field.arguments and #field.arguments > 0 then
		argObj = {}
		Array.forEach(field.arguments, function(ref)
			local name, value = ref.name, ref.value
			valueToObjectRepresentation(argObj, name, value, variables)
		end)
	end

	return getStoreKeyName(field.name.value, argObj, directivesObj)
end

local KNOWN_DIRECTIVES = {
	"connection",
	"include",
	"skip",
	"client",
	"rest",
	"export",
}

getStoreKeyName = Object.assign(
	setmetatable({}, {
		__call = function(_self, fieldName: string, args, directives)
			if args and directives and directives.connection and directives.connection.key then
				if directives.connection.filter and #directives.connection.filter > 0 then
					local filterKeys
					if directives.connection.filter then
						filterKeys = directives.connection.filter
					else
						filterKeys = {}
					end

					Array.sort(filterKeys, nil)

					local filteredArgs = {}
					Array.forEach(filterKeys, function(filterKey)
						filteredArgs[filterKey] = args[filterKey]
					end)

					return ("%s(%s)"):format(directives.connection.key, stringify(filteredArgs))
				end
				return directives.connection.key
			end

			local completeFieldName = fieldName

			if args then
				local stringifiedArgs = stringify(args)
				completeFieldName ..= ("(%s)"):format(stringifiedArgs)
			end

			if directives then
				objectKeysForEach(directives, function(key)
					if Array.indexOf(KNOWN_DIRECTIVES, key) ~= -1 then
						return
					end

					if directives[key] and next(directives[key]) ~= nil then
						completeFieldName ..= ("@%s(%s)"):format(key, stringify(directives[key]))
					else
						completeFieldName ..= ("@%s"):format(key)
					end
				end)
			end

			return completeFieldName
		end,
	}),
	{
		setStringify = function(self, stringify2)
			local previous = stringify
			stringify = stringify2
			return previous
		end,
	}
)
StoreUtils.getStoreKeyName = getStoreKeyName

function stringify(value): string
	if not isNonNullObject(value) then
		return HttpService:JSONEncode(value)
	end
	local entries = Array.map(Array.sort(Object.keys(value), nil), function(key)
		return { key, stringify(value[key]) }
	end)

	if Array.isArray(value) then
		return ("[%s]"):format(Array.join(
			Array.map(entries, function(entry)
				return entry[2]
			end),
			","
		))
	end
	return ("{%s}"):format(Array.join(
		Array.map(entries, function(entry)
			return ('"%s":%s'):format(entry[1], entry[2])
		end),
		","
	))
end

function StoreUtils.argumentsObjectFromField(field, variables)
	if field.arguments and #field.arguments > 0 then
		local argObj = {}
		Array.forEach(field.arguments, function(ref)
			local name, value = ref.name, ref.value
			valueToObjectRepresentation(argObj, name, value, variables)
		end)
		return argObj
	end
	return nil
end

local function resultKeyNameFromField(field) -- 1 equivalent call inferred from this helper
	if field.alias then
		return field.alias.value
	end
	return field.name.value
end

StoreUtils.resultKeyNameFromField = resultKeyNameFromField

local function getTypenameFromResult(result, selectionSet, fragmentMap)
	if typeof(result.__typename) == "string" then
		return result.__typename
	end

	for _, selection in ipairs(selectionSet.selections) do
		if isField(selection) then
			if selection.name.value == "__typename" then
				return result[resultKeyNameFromField(selection)] -- inferred equivalent call
			end
		else
			local typename = getTypenameFromResult(
				result,
				getFragmentFromSelection(selection, fragmentMap).selectionSet,
				fragmentMap
			)

			if typeof(typename) == "string" then
				return typename
			end
		end
	end
	return nil
end
StoreUtils.getTypenameFromResult = getTypenameFromResult

function isField(selection): boolean
	return selection.kind == "Field"
end
StoreUtils.isField = isField

function StoreUtils.isInlineFragment(p): boolean
	return p.kind == "InlineFragment"
end

return StoreUtils