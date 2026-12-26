-- 26 of 26 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local HttpService = game:GetService("HttpService")

local routersModule = script.Parent
local RoactNavigationModule = routersModule.Parent
local Packages = RoactNavigationModule.Parent

local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object
local String = LuauPolyfill.String
local Number = LuauPolyfill.Number
local RegExp = require(Packages.RegExp)

local function TypeError(message) -- 1 equivalent call inferred from this helper
	return message
end

local function encodeURIComponent(value) -- 1 equivalent call inferred from this helper
	return HttpService:UrlEncode(value)
end

local function strictUriEncode(value: string): (string, number)
	return encodeURIComponent(value):gsub("[!'%(%)%*]", function(text) -- inferred equivalent call
		return (("%%%x"):format(text:byte())):upper()
	end)
end

local decodeComponent = require(routersModule.decodeURIComponent)
local splitOnFirst = require(routersModule.splitOnFirst)

local encode
local decode

local exports = {}

local function newNumber(value): number -- 4 equivalent calls inferred from this helper
	return tonumber(value) or (0 / 0)
end

local function encoderForArrayFormat(options)
	local arrayFormat = options.arrayFormat
	if arrayFormat == "index" then
		return function(key)
			return function(result, value)
				local index = #result
				if options.skipNull and value == nil then
					return result
				end

				if value == nil then
					return Array.concat(result, {
						table.concat({
							encode(key, options),
							"[",
							index,
							"]",
						}, ""),
					})
				end

				return Array.concat(result, {
					table.concat({
						encode(key, options),
						"[",
						encode(index, options),
						"]=",
						encode(value, options),
					}, ""),
				})
			end
		end
	elseif arrayFormat == "bracket" then
		return function(key)
			return function(result, value)
				if options.skipNull and value == nil then
					return result
				end

				if value == nil then
					return Array.concat(result, {
						table.concat({ encode(key, options), "[]" }, ""),
					})
				end

				return Array.concat(result, {
					table.concat({ encode(key, options), "[]=", encode(value, options) }, ""),
				})
			end
		end
	elseif arrayFormat == "comma" or arrayFormat == "separator" then
		return function(key)
			return function(result, value)
				if value == nil or #value == 0 then
					return result
				end

				if #result == 0 then
					return {
						table.concat({ encode(key, options), "=", encode(key, options) }, ""),
					}
				end

				return {
					table.concat({ result, encode(key, options) }, options.arrayFormatSeparator),
				}
			end
		end
	end
	return function(key)
		return function(result, value)
			if options.skipNull and value == nil then
				return result
			end

			if value == nil then
				return Array.concat(result, { encode(key, options) })
			end

			return Array.concat(result, {
				table.concat({ encode(key, options), "=", encode(value, options) }, ""),
			})
		end
	end
end

local function parserForArrayFormat(options)
	local result
	local arrayFormat = options.arrayFormat
	if arrayFormat == "index" then
		return function(key, value, accumulator)
			result = RegExp("\\[(\\d*)\\]$"):exec(key)

			key = key:gsub("%[%d*%]$", "")

			if not result then
				accumulator[key] = value
				return
			end

			if accumulator[key] == nil then
				accumulator[key] = {}
			end

			accumulator[key][result[2]] = value
		end
	elseif arrayFormat == "bracket" then
		return function(key, value, accumulator)
			result = RegExp("(\\[\\])$"):exec(key)
			key = key:gsub("%[%]$", "")

			if not result then
				accumulator[key] = value
				return
			end

			if accumulator[key] == nil then
				accumulator[key] = { value }
				return
			end

			accumulator[key] = Array.concat({}, accumulator[key], value)
		end
	elseif arrayFormat == "comma" or arrayFormat == "separator" then
		return function(key, value, accumulator)
			local isArray = type(value) == "string" and string.find(value, options.arrayFormatSeparator, 1, true) ~= nil

			local newValue
			if isArray then
				newValue = Array.map(value:split(options.arrayFormatSeparator), function(value)
					return decode(value, options)
				end)
			elseif value ~= nil then
				newValue = decode(value, options)
			end

			accumulator[key] = newValue
		end
	end
	return function(key, value, accumulator)
		if accumulator[key] == nil then
			accumulator[key] = value
			return
		end

		accumulator[key] = Array.concat({}, accumulator[key], value)
	end
end

local function validateArrayFormatSeparator(value) -- 2 equivalent calls inferred from this helper
	if type(value) ~= "string" or #value ~= 1 then
		error(TypeError("arrayFormatSeparator must be single character string")) -- inferred equivalent call
	end
end

function encode(value, options)
	if options.encode then
		if options.strict then
			return strictUriEncode(value)
		end

		return encodeURIComponent(value)
	end

	return value
end

function decode(value, options)
	if options.decode then
		return decodeComponent(value)
	end

	return value
end

local function keysSorter(input)
	if Array.isArray(input) then
		return Array.sort(input)
	end
	if type(input) == "table" then
		return Array.map(
			Array.sort(keysSorter(Object.keys(input)), function(a, b)
				return newNumber(a) - newNumber(b) -- inferred equivalent call
			end),
			function(key)
				return input[key]
			end
		)
	end

	return input
end

local function removeHash(input) -- 3 equivalent calls inferred from this helper
	local hashStart = input:find("#")
	if hashStart ~= nil then
		input = input:sub(1, hashStart - 1)
	end

	return input
end

local function getHash(url) -- 1 equivalent call inferred from this helper
	local hash = ""
	local hashStart = url:find("#")
	if hashStart ~= nil then
		hash = url:sub(hashStart)
	end

	return hash
end

local function extract(input) -- 1 equivalent call inferred from this helper
	input = removeHash(input) -- inferred equivalent call
	local queryStart = input:find("?", 1, true)
	if queryStart == nil then
		return ""
	end

	return input:sub(queryStart + 1)
end

local function parseValue(value, options)
	if
		options.parseNumbers
		and not Number.isNaN(newNumber(value)) -- inferred equivalent call
		and type(value) == "string"
		and String.trim(value) ~= ""
	then
		value = newNumber(value) -- inferred equivalent call
		return value
	elseif
		options.parseBooleans
		and value ~= nil
		and (string.lower(value) == "true" or string.lower(value) == "false")
	then
		value = string.lower(value) == "true"
	end

	return value
end

local function parse(input, options)
	options = Object.assign({
		decode = true,
		sort = true,
		arrayFormat = "none",
		arrayFormatSeparator = ",",
		parseNumbers = false,
		parseBooleans = false,
	}, options)
	validateArrayFormatSeparator(options.arrayFormatSeparator) -- inferred equivalent call

	local formatter = parserForArrayFormat(options)

	local ret = {}

	if type(input) ~= "string" then
		return ret
	end

	input = string.gsub(String.trim(input), "^[%?#&]", "")

	if input == "" then
		return ret
	end

	for _, param in input:split("&") do
		local splitOnFirstResult = splitOnFirst(if options.decode then string.gsub(param, "%+", " ") else param, "=")
		local key = splitOnFirstResult[1]
		local value = splitOnFirstResult[2]

		if value ~= nil and options.arrayFormat ~= "comma" then
			value = decode(value, options)
		end

		formatter(decode(key, options), value, ret)
	end

	for key in ret do
		local value = ret[key]
		if type(value) == "table" then
			for k in value do
				value[k] = parseValue(value[k], options)
			end
		else
			ret[key] = parseValue(value, options)
		end
	end

	if options.sort == false then
		return ret
	end

	local keys
	if options.sort == true then
		keys = Array.sort(Object.keys(ret))
	else
		keys = Array.sort(Object.keys(ret), options.sort)
	end

	return Array.reduce(keys, function(result, key)
		local value = ret[key]

		if Boolean.toJSBoolean(value) and type(value) == "table" and not Array.isArray(value) then
			result[key] = keysSorter(value)
		else
			result[key] = value
		end

		return result
	end, {})
end

exports.extract = extract
exports.parse = parse

function exports.stringify(object, options): string
	if not object then
		return ""
	end

	options = Object.assign({
		encode = true,
		strict = true,
		arrayFormat = "none",
		arrayFormatSeparator = ",",
	}, options)
	validateArrayFormatSeparator(options.arrayFormatSeparator) -- inferred equivalent call

	local formatter = encoderForArrayFormat(options)
	local objectCopy = table.clone(object)

	local keys = Object.keys(objectCopy)

	if options.sort ~= false then
		Array.sort(keys, options.sort)
	end

	return table.concat(
		Array.filter(
			Array.map(keys, function(key)
				local value = object[key]

				if value == nil then
					return encode(key, options)
				end

				if Array.isArray(value) then
					return table.concat(Array.reduce(value, formatter(key), {}), "&")
				end

				return encode(key, options) + "=" + encode(value, options)
			end),
			function(p)
				return p.length > 0
			end
		),
		"&"
	)
end

function exports.parseUrl(input, options)
	return {
		url = removeHash(input):split("?")[1] or "", -- inferred equivalent call
		query = parse(extract(input), options), -- inferred equivalent call
	}
end

function exports.stringifyUrl(input, options): string
	local url = removeHash(input.url):split("?")[1] or "" -- inferred equivalent call
	local queryFromUrl = exports.extract(input.url)
	local parsedQueryFromUrl = exports.parse(queryFromUrl)
	local hash = getHash(input.url) -- inferred equivalent call
	local query = Object.assign(parsedQueryFromUrl, input.query)
	local queryString = exports.stringify(query, options)
	if queryString then
		queryString = ("?%s"):format(queryString)
	end

	return ("%s%s%s"):format(url, queryString, hash)
end

return exports