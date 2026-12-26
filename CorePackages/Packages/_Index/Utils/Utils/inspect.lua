local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object
local instanceof = LuauPolyfill.instanceof

local Error = LuauPolyfill.Error

local Inspect = {}

local formatValue
local formatObjectValue
local formatArray
local isJSONable
local formatObject
local getObjectTag

local GraphQLError = require(Package.GraphQL).GraphQLError

local isAggregateError = require(script.Parent.AggregateError).isAggregateError

function Inspect.inspect(value)
	return formatValue(value, {})
end

function formatValue(value, list)
	local typeName = typeof(value)
	if typeName == "string" then
		return '"' .. value .. '"'
	end

	if typeName == "function" then
		local info = debug.info(value, "n")
		return if Boolean.toJSBoolean(info) then ("[function %s]"):format(info) else "[function]"
	end

	if typeName == "table" then
		return formatObjectValue(value, list)
	end

	return tostring(value)
end

local function formatError(data): string -- 1 equivalent call inferred from this helper
	if instanceof(data, GraphQLError) then
		return tostring(data)
	end
	return ("%s: %s;\n %s"):format(tostring(data.name), tostring(data.message), tostring(data.stack))
end

function formatObjectValue(object, list)
	if object == nil then
		return "null"
	end
	if instanceof(object, Error) then
		if isAggregateError(object) then
			return formatError(object) .. "\n" .. formatArray(object.errors, list) -- inferred equivalent call
		end

		return formatError(object)
	end

	if Boolean.toJSBoolean(Array.includes(list, object)) then
		return "[Circular]"
	end

	local concat = Array.concat({}, list, { object })

	if Boolean.toJSBoolean(isJSONable(object)) then
		local json = object:toJSON()

		if json ~= object then
			return if typeof(json) == "string" then json else formatValue(json, concat)
		end
	elseif Boolean.toJSBoolean(Array.isArray(object)) then
		return formatArray(object, concat)
	end

	return formatObject(object, concat)
end

function isJSONable(object): boolean
	return typeof(object.toJSON) == "function"
end

function formatObject(object, list): string
	local entries = Object.entries(object)

	if #entries == 0 then
		return "{}"
	end

	if #list > 3 then
		return "[" .. tostring(getObjectTag(object)) .. "]"
	end
	local mapped = Array.map(entries, function(entry): string
		local v, value = table.unpack(entry, 1, 2)
		return tostring(v) .. ": " .. tostring(formatValue(value, list))
	end)

	return "{ " .. tostring(Array.join(mapped, ", ")) .. " }"
end

function formatArray(list, list2): string
	if #list == 0 then
		return "[]"
	end

	if #list2 > 3 then
		return "[Array]"
	end

	local len = #list
	local len2 = #list

	local list3 = {}

	local i = 1
	while i <= len do
		table.insert(list3, formatValue(list[i], list2))

		i += 1
	end

	if len2 == 1 then
		table.insert(list3, "... 1 more item")
	elseif len2 > 1 then
		table.insert(list3, ("... %s more items"):format(tostring(len2)))
	end

	return "[" .. tostring(Array.join(list3, ", ")) .. "]"
end

function getObjectTag(_): string
	return "Object"
end

return Inspect