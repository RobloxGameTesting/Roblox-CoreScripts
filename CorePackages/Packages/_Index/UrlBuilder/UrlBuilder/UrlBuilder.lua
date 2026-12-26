local Package = script.Parent.Parent

local Cryo = require(Package.Cryo)
local StringUtilities = require(Package.StringUtilities)
local StringTrim = StringUtilities.StringTrim
local StringSplit = StringUtilities.StringSplit
local encodeURIComponent = require(script.Parent.encodeURIComponent)
local UrlBase = require(script.Parent.UrlBase)

local GameUrlPatterns = require(script.Parent.UrlPatterns.GameUrlPatterns)
local UserUrlPatterns = require(script.Parent.UrlPatterns.UserUrlPatterns)
local StaticUrlPatterns = require(script.Parent.UrlPatterns.StaticUrlPatterns)
local CatalogUrlPatterns = require(script.Parent.UrlPatterns.CatalogUrlPatterns)
local EconomyUrlPatterns = require(script.Parent.UrlPatterns.EconomyUrlPatterns)
local ShareLinksUrlPatterns = require(script.Parent.UrlPatterns.ShareLinksUrlPatterns)
local UserModerationPatterns = require(script.Parent.UrlPatterns.UserModerationPatterns)
local AccountInformationPatterns = require(script.Parent.UrlPatterns.AccountInformationPatterns)
local VirtualEventsUrlPatterns = require(script.Parent.UrlPatterns.VirtualEventsUrlPatterns)
local PlatformAuthPatterns = require(script.Parent.UrlPatterns.PlatformAuthPatterns)

local UrlBuilder = {}

local function splitAndTrim(p, p2, p3)
	local stringSplit = StringSplit(p, p2, p3)
	stringSplit = Cryo.List.map(stringSplit, function(p)
		return StringTrim(p)
	end)
	stringSplit = Cryo.List.filter(stringSplit, function(list)
		return #list > 0
	end)
	return stringSplit
end

local function validateValueType(value): boolean
	local typeName = type(value)
	if typeName == "string" then
		return true
	elseif typeName == "number" then
		return true
	elseif typeName == "table" then
		for _, v in ipairs(value) do
			local typeName2 = type(v)
			if typeName2 ~= "string" and typeName2 ~= "number" then
				return false
			end
		end
		return true
	end
	return false
end

local function assertPlaceholder(text) -- 1 equivalent call inferred from this helper
	if string.sub(text, 1, 1) == "{" then
		assert(string.sub(text, -1, -1) == "}", "invalid pattern: placeholder items should end with `}`")
	end
end

local function assertElementIsValid(data, flag)
	assert(type(data) == "table", "invalid pattern: elements should all be tables")
	if flag then
		assert(type(data.name) == "string", "invalid pattern: element name should be a string")
		assert(#data.name > 0, "invalid pattern: element name should not be empty")
	end
	assert(
		type(data.value) == "string" or type(data.value) == "number",
		"invalid pattern: element value should be a string or number"
	)

	if type(data.value) == "string" then
		assertPlaceholder(data.value) -- inferred equivalent call
	end
	if data.optional ~= nil then
		assert(type(data.optional) == "boolean", "invalid pattern: element optional should be a boolean")
	end
	if data.default ~= nil then
		assert(
			validateValueType(data.default),
			"invalid pattern: element default should be a string, number, or a table of strings and numbers only"
		)
	end

	if data.collect ~= nil then
		assert(
			data.collect == "multi" or data.collect == "csv",
			"invalid pattern: element optional should be one of `multi`, `csv`"
		)
	end
end

local function assertPatternIsValid(data)
	assert(type(data.base) == "string", "invalid pattern: base should be a string")
	assert(#data.base > 0, "invalid pattern: base should not be empty")
	assert(type(data.path) == "table", "invalid pattern: path should be a table")
	for _, data2 in ipairs(data.path) do
		assertElementIsValid(data2, false)
	end
	if data.query ~= nil then
		assert(type(data.query) == "table", "invalid pattern: query should be a table")
	end
	if type(data.query) == "table" then
		for _, data2 in ipairs(data.query) do
			assertElementIsValid(data2, true)
		end
	end
	if data.hash ~= nil then
		assert(type(data.hash) == "table", "invalid pattern: hash should be a table")
	end
end

local function buildElementsFromString(p, flag) -- 3 equivalent calls inferred from this helper
	local text = flag and "&" or "/"
	p = splitAndTrim(p, text)
	p = Cryo.List.map(p, function(p)
		local name
		local text = StringTrim(p)
		local optional
		local default
		local collect
		if flag then
			local stringSplit = StringSplit(text, "=", 2)
			name = StringTrim(stringSplit[1])
			text = stringSplit[2]
			if string.sub(name, 1, 1) == "{" then
				name = StringTrim(name, "{}")
				name = StringSplit(name, "|", 2)[1]
				if text == nil then
					text = stringSplit[1]
				end
				name = StringTrim(name)
			end
			collect = "multi"
		end
		if text ~= nil and string.find(text, "^{.*}$") then
			text = StringTrim(text, "{}")
			local defaults = StringSplit(text, "|", 2)
			local stringTrim = StringTrim(defaults[1])
			if #defaults > 1 then
				optional = true
				if #defaults[2] > 1 then
					default = defaults[2]
				end
			end
			text = "{" .. stringTrim .. "}"
		end
		return {
			name = name,
			value = text,
			optional = optional,
			default = default,
			collect = collect,
		}
	end)
	return p
end

local function buildQueryStringFromTable(query): string
	local texts = {}
	for k, item in pairs(query) do
		table.insert(texts, k .. "=" .. item)
	end
	return table.concat(texts, "&")
end

local function simplifyPattern(data)
	local base = data.base
	local path = data.path
	local query = data.query
	local hash = data.hash
	if base ~= nil and UrlBase[string.upper(base)] ~= nil then
		base = UrlBase[string.upper(base)]
	end
	if type(path) == "string" then
		path = buildElementsFromString(path, false) -- inferred equivalent call
	end
	if type(query) == "table" and query[1] == nil then
		query = buildQueryStringFromTable(query)
	end
	if type(query) == "string" then
		query = buildElementsFromString(query, true) -- inferred equivalent call
	end
	if type(hash) == "string" then
		hash = buildElementsFromString(hash, false) -- inferred equivalent call
	end
	return {
		base = base,
		path = path,
		query = query,
		hash = hash,
	}
end

local function concatValues(list, flag): string
	list = Cryo.List.filter(list, function(list): boolean
		if flag then
			return #splitAndTrim(list, "=") > 1
		end
		return #list > 0
	end)

	local separator = flag and "&" or "/"
	return table.concat(list, separator)
end

local function resolveElement(option, dict, p)
	if dict == nil then
		dict = {}
	end
	local list

	if type(option.value) == "string" and string.sub(option.value, 1, 1) == "{" then
		list = dict[string.sub(option.value, 2, -2)]
		if list == nil then
			list = option.default
		end
		if not option.optional then
			assert(list ~= nil, "UrlBuilder: missing parameter: `" .. option.value .. "`")
		end
		if list == nil then
			list = {}
		end
		assert(
			validateValueType(list),
			"UrlBuilder: invalid parameter: `" .. option.value .. "`, "
				.. "should be a string, number, or a table of strings and numbers only"
		)
	else
		list = option.value
	end
	if type(list) ~= "table" then
		list = { list }
	end
	list = Cryo.List.map(list, function(item)
		return encodeURIComponent(tostring(item))
	end)
	if p then
		if option.collect == "csv" then
			list = { table.concat(list, "%2C") }
		end
		list = Cryo.List.map(list, function(item)
			return encodeURIComponent(option.name) .. "=" .. item
		end)
	end
	return concatValues(list, p)
end

local function resolveElementList(options, p, p2)
	local mapped = Cryo.List.map(options or {}, function(option)
		return resolveElement(option, p, p2)
	end)
	return concatValues(mapped, p2)
end

function UrlBuilder.new(data)
	data = simplifyPattern(data)
	assertPatternIsValid(data)
	return function(p, p2)
		local text = StringTrim(data.base, "/", { right = true })
		local elementList = resolveElementList(data.path, p, false)
		if #elementList > 0 then
			text ..= "/" .. elementList
		end

		if string.match(text, "[^/]/[^/]") == nil then
			text ..= "/"
		end
		local elementList2 = resolveElementList(data.query, p, true)
		if #elementList2 > 0 then
			text ..= "?" .. elementList2
		end
		local elementList3 = resolveElementList(data.hash, p, false)
		if #elementList3 > 0 then
			text ..= "#" .. elementList3
		end

		if p2 then
			if text ~= p2 then
				warn("UrlBuilder: unexpected output for pattern:")
				warn("UrlBuilder: expected `" .. p2 .. "`")
				warn("UrlBuilder: actual `" .. text .. "`")
			end
			return p2
		end
		return text
	end
end

function UrlBuilder.fromString(text)
	local stringSplit = StringSplit(text, ":", 2)
	if #stringSplit < 2 then
		stringSplit = { "", stringSplit[1] }
	end
	local text2 = stringSplit[1]
	stringSplit = StringSplit(stringSplit[2], "%#", 2)
	local v = stringSplit[2] or ""
	stringSplit = StringSplit(stringSplit[1], "%?", 2)
	local text3 = stringSplit[1] or ""
	local v2 = stringSplit[2] or ""

	if string.sub(text3, 1, 2) == "//" then
		local stringSplit2 = StringSplit(string.sub(text3, 3), "/", 2)
		text2 ..= "://" .. stringSplit2[1]
		text3 = stringSplit2[2] or "/"
	end
	return UrlBuilder.new({
		base = StringTrim(text2),
		path = StringTrim(text3),
		query = StringTrim(v2),
		hash = StringTrim(v),
	})
end

function UrlBuilder.addQueryString(p, p2)
	local text = StringTrim(p)
	local start = string.find(text, "%?")
	if start == nil then
		text ..= "?"
	elseif start < #text then
		text ..= "&"
	end
	local list = Cryo.Dictionary.keys(p2)
	list = Cryo.List.map(list, function(item)
		return "{" .. item .. "}"
	end)
	list = table.concat(list, "&")
	text ..= list
	return UrlBuilder.fromString(text)(p2)
end

UrlBuilder.game = GameUrlPatterns(UrlBuilder)
UrlBuilder.user = UserUrlPatterns(UrlBuilder)
UrlBuilder.catalog = CatalogUrlPatterns(UrlBuilder)
UrlBuilder.static = StaticUrlPatterns(UrlBuilder)
UrlBuilder.usermoderation = UserModerationPatterns(UrlBuilder)
UrlBuilder.accountinformation = AccountInformationPatterns(UrlBuilder)
UrlBuilder.sharelinks = ShareLinksUrlPatterns(UrlBuilder)
UrlBuilder.economy = EconomyUrlPatterns(UrlBuilder)
UrlBuilder.virtualevents = VirtualEventsUrlPatterns(UrlBuilder)
UrlBuilder.PlatformAuth = PlatformAuthPatterns(UrlBuilder)

return UrlBuilder