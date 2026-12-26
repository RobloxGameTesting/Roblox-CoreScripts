local parent = script.Parent
local parent2 = parent.Parent

local Cryo = require(parent2.Cryo)
local Regex = require(script.Parent.Regex)
local RegExp = require(parent2.RegExp)

local StringUtilities = require(parent2.StringUtilities)
local StringSplit = StringUtilities.StringSplit
local StringTrim = StringUtilities.StringTrim
local ParseQuery = StringUtilities.ParseQuery

local FFlagAppChatEarlyTestingLinks = require(parent2.SharedFlags).FFlagAppChatEarlyTestingLinks

local Types = require(script.Parent.Types)

local function filterParams(p, optional: boolean) -- 3 equivalent calls inferred from this helper
	return Cryo.List.filter(p, function(p)
		return p.optional == optional or not optional and p.optional == nil
	end)
end

local function requiredParams(p)
	return filterParams(p, false)
end

local function optionalParams(value)
	return filterParams(value, true)
end

local function mapValidToArgName(options) -- 1 equivalent call inferred from this helper
	return function(p)
		local matchWhole = Regex.matchWhole(Regex.oneOrMore(p.pattern))
		local option = options[p.name]

		if FFlagAppChatEarlyTestingLinks and type(option) ~= "string" then
			return nil
		end
		if option ~= nil and RegExp(matchWhole):exec(option) then
			return p.name
		end
		return nil
	end
end

local function validateParams(options, params)
	local options2 = options or {}
	local filteredParams = filterParams(params, false) -- inferred equivalent call
	local mappedValid = mapValidToArgName(options2) -- inferred equivalent call
	local filteredMap = Cryo.List.filterMap(filteredParams, mappedValid)
	if #filteredMap ~= #filteredParams then
		return false, {}
	end
	local filteredParams2 = filterParams(params, true) -- inferred equivalent call
	local filteredMap2 = Cryo.List.filterMap(filteredParams2, mappedValid)
	local joined = Cryo.List.join(filteredMap, filteredMap2)
	local set = Cryo.List.toSet(joined)
	local filtered = Cryo.Dictionary.filter(options2, function(_, key)
		return set[key] ~= nil
	end)
	return true, filtered
end

local function validatePathParams(path, pathParams)
	if #path < #filterParams(pathParams, false) then -- inferred equivalent call
		return false, {}
	end

	local mapped = Cryo.Dictionary.map(pathParams, function(pathParam, key)
		return path[key], pathParam.name
	end)
	return validateParams(mapped, pathParams)
end

local function validateUrlParams(url, options)
	local stringTrim = if url.path then StringTrim(url.path, "/") else ""
	local stringSplit = if stringTrim ~= "" then StringSplit(stringTrim, "/") else {}

	local query = ParseQuery(url.query)
	query = Cryo.Dictionary.map(query, function(list)
		return if #list == 1 then list[1] else list
	end)

	local success, result = validatePathParams(stringSplit, options.pathParams or {})
	if not success then
		return false, {}
	end

	local success2, result2 = validateParams(query, options.queryParams or {})
	if not success2 then
		return false, {}
	end

	return true, Cryo.Dictionary.union(result, result2)
end

local function validateUrlMatch(p, items)
	for k, item in items do
		if RegExp(k, "i"):test(p.matchedPath) then
			local v, v2 = validateUrlParams(p.url, item)
			if v then
				return v, item.paramCallback(v2)
			end
		end
	end
	return false, nil
end

return {
	validateUrlMatch = validateUrlMatch,
	validateUrlParams = validateUrlParams,
}