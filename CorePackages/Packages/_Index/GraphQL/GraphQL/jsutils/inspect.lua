-- 4 of 5 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local HttpService = game:GetService("HttpService")

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent.Parent
local parent4 = parent3.Parent
local LuauPolyfill = require(parent4.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object

local NULL = require(parent2.luaUtils.null)

local formatValue
local formatObjectValue
local formatArray
local formatObject
local getObjectTag

local function inspect(value)
	return formatValue(value, {})
end

function formatValue(value, seenValues)
	local valueType = typeof(value)
	if valueType == "string" then
		return HttpService:JSONEncode(value)
	elseif valueType == "number" then
		if value ~= value then
			return "NaN"
		elseif value == math.huge then
			return "Infinity"
		elseif value == -math.huge then
			return "-Infinity"
		end
		return tostring(value)
	elseif valueType == "function" then
		return "[function]"
	elseif valueType == "table" then
		if value == NULL then
			return "null"
		end
		return formatObjectValue(value, seenValues)
	end
	return tostring(value)
end

function formatObjectValue(value, previouslySeenValues)
	if table.find(previouslySeenValues, value) ~= nil then
		return "[Circular]"
	end

	local seenValues = { unpack(previouslySeenValues) }
	table.insert(seenValues, value)

	if typeof(value.toJSON) == "function" then
		local jsonValue = value:toJSON(value)

		if jsonValue ~= value then
			if typeof(jsonValue) == "string" then
				return jsonValue
			end
			return formatValue(jsonValue, seenValues)
		end
	elseif Array.isArray(value) then
		return formatArray(value, seenValues)
	end

	return formatObject(value, seenValues)
end

function formatObject(object, seenValues)
	local keys = Object.keys(object)

	if #keys == 0 then
		return "{}"
	end
	if #seenValues > 2 then
		return "[" .. getObjectTag(object) .. "]"
	end

	local properties = {}
	for i = 1, #keys do
		local key = keys[i]
		local value = formatValue(object[key], seenValues)

		properties[i] = key .. ": " .. value
	end

	return "{ " .. table.concat(properties, ", ") .. " }"
end

function formatArray(array, seenValues): string
	local length = #array
	if length == 0 then
		return "[]"
	end
	if #seenValues > 2 then
		return "[Array]"
	end

	local len = math.min(10, length)
	local remaining = length - len
	local items = {}

	for i = 1, len do
		items[i] = formatValue(array[i], seenValues)
	end

	if remaining == 1 then
		table.insert(items, "... 1 more item")
	elseif remaining > 1 then
		table.insert(items, ("... %d more items"):format(remaining))
	end

	return "[" .. table.concat(items, ", ") .. "]"
end

function getObjectTag(_): string
	return "Object"
end

return { inspect = inspect }