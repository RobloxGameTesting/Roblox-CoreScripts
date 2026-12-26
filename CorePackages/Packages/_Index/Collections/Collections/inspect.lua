-- 10 of 10 functions are the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local HttpService = game:GetService("HttpService")

local Collections = script.Parent
local Packages = Collections.Parent

local isArray = require(Collections.Array.isArray)
local ES7Types = require(Packages.ES7Types)

local formatValue
local formatObjectValue
local formatArray
local formatObject
local getObjectTag

local function inspect(value, options)
	local inspectOptions = options or { depth = 2 }
	local depth = inspectOptions.depth or 2
	inspectOptions.depth = if depth >= 0 then depth else 2
	return formatValue(value, {}, inspectOptions)
end

local function isIndexKey(key, contiguousLength): boolean -- 1 equivalent call inferred from this helper
	return type(key) == "number" and key <= contiguousLength and key >= 1 and math.floor(key) == key
end

local function getTableLength(tbl) -- 1 equivalent call inferred from this helper
	local length = 1
	local value = rawget(tbl, length)
	while value ~= nil do
		length += 1
		value = rawget(tbl, length)
	end
	return length - 1
end

local function sortKeysForPrinting(a, b): boolean
	local typeofA = type(a)
	local typeofB = type(b)

	if typeofA == typeofB and (typeofA == "number" or typeofA == "string") then
		return a < b
	end

	return typeofA < typeofB
end

local function rawpairs(tbl) -- 1 equivalent call inferred from this helper
	return next, tbl, nil
end

local function getFragmentedKeys(tbl)
	local keys = {}
	local keysLength = 0
	local tableLength = getTableLength(tbl) -- inferred equivalent call

	for key, _ in rawpairs(tbl) do -- inferred equivalent call
		if not isIndexKey(key, tableLength) then -- inferred equivalent call
			keysLength += 1
			keys[keysLength] = key
		end
	end
	table.sort(keys, sortKeysForPrinting)
	return keys, keysLength, tableLength
end

function formatValue(value, seenValues, options)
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
		local result = "[function"
		local functionName = debug.info(value, "n")
		if functionName ~= nil and functionName ~= "" then
			result ..= " " .. functionName
		end
		return result .. "]"
	elseif valueType == "table" then
		return formatObjectValue(value, seenValues, options)
	end
	return tostring(value)
end

function formatObjectValue(value, previouslySeenValues, options)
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
			return formatValue(jsonValue, seenValues, options)
		end
	elseif isArray(value) then
		return formatArray(value, seenValues, options)
	end

	return formatObject(value, seenValues, options)
end

function formatObject(object, seenValues, options)
	local result = ""
	local mt = getmetatable(object)
	if mt and rawget(mt, "__tostring") then
		return tostring(object)
	end

	local fragmentedKeys, fragmentedKeysLength, keysLength = getFragmentedKeys(object)

	if keysLength == 0 and fragmentedKeysLength == 0 then
		return result .. "{}"
	end

	if #seenValues > options.depth then
		return result .. "[" .. getObjectTag(object) .. "]"
	end

	local properties = {}
	for i = 1, keysLength do
		local value = formatValue(object[i], seenValues, options)

		table.insert(properties, value)
	end

	for i = 1, fragmentedKeysLength do
		local key = fragmentedKeys[i]
		local value = formatValue(object[key], seenValues, options)

		table.insert(properties, key .. ": " .. value)
	end

	return result .. "{ " .. table.concat(properties, ", ") .. " }"
end

function formatArray(array, seenValues, options): string
	local length = #array
	if length == 0 then
		return "[]"
	end
	if #seenValues > options.depth then
		return "[Array]"
	end

	local len = math.min(10, length)
	local remaining = length - len
	local items = {}

	for i = 1, len do
		items[i] = formatValue(array[i], seenValues, options)
	end

	if remaining == 1 then
		table.insert(items, "... 1 more item")
	elseif remaining > 1 then
		table.insert(items, ("... %s more items"):format(tostring(remaining)))
	end

	return "[" .. table.concat(items, ", ") .. "]"
end

function getObjectTag(_): string
	return "Object"
end

return inspect