-- 8 of 8 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local RoactNavigationModule = script.Parent.Parent
local Packages = RoactNavigationModule.Parent

local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array
local RegExp = require(Packages.RegExp)

local function stringMatch(stringValue, regex)
	local currentMatches = regex:exec(stringValue)
	local matches = {}

	while currentMatches do
		local match = currentMatches[1]
		table.insert(matches, match)
		local nextInput = currentMatches.input:sub(currentMatches.index + match:len())
		currentMatches = regex:exec(nextInput)
	end

	return matches
end

local function TypeError(message)
	return message
end

local uriEscapeMatcher = RegExp("(%[a-fA-F0-9]{2})+", "i")

local function decodeURIComponent(uri)
	local matches = uriEscapeMatcher:exec(uri)

	local result = uri

	if matches then
		local numbers = {}
		for hex in matches[1]:gmatch("%%(%x%x)") do
			local value = tonumber(hex, 16)
			if value >= 128 then
				error("malformed URI sequence")
			end
			table.insert(numbers, value)
		end

		result = utf8.char(unpack(numbers))
	end

	return result
end

local singleMatcher = RegExp("%[a-fA-F0-9]{2}", "i")
local multiMatcher = RegExp("(%[a-fA-F0-9]{2})+", "i")

local function decodeComponents(components, split)
	local success, result = pcall(decodeURIComponent, table.concat(components, ""))

	if success then
		return result
	end

	if #components == 1 then
		return components
	end

	split = split or 1

	local left = Array.slice(components, 1, split + 1)
	local right = Array.slice(components, split + 1)

	return Array.concat(decodeComponents(left), decodeComponents(right))
end

local function decode(input)
	local success, result = pcall(decodeURIComponent, input)

	if success then
		return result
	end

	local tokens = stringMatch(input, singleMatcher)

	local i = 2
	while tokens[i] do
		input = table.concat(decodeComponents(tokens, i), "")

		tokens = stringMatch(input, singleMatcher)
		i += 1
	end

	return input
end

local function escapePercent(text): string -- 2 equivalent calls inferred from this helper
	local text2 = text:gsub("%%", "%%%%")
	return text2
end

local function customDecodeURIComponent(input)
	local uFFFD = utf8.char(65533)
	local replaceMap = {
		["%FE%FF"] = uFFFD .. uFFFD,
		["%FF%FE"] = uFFFD .. uFFFD,
	}

	local entries = { "%FE%FF", "%FF%FE" }

	local matches = multiMatcher:exec(input)
	while matches do
		local match = matches[1]

		local ok, replaceWith = xpcall(decodeURIComponent, function(_err)
			local result = decode(match)

			if result ~= match then
				if replaceMap[match] == nil then
					table.insert(entries, match)
				end
				replaceMap[match] = result
			end
		end, match)
		if ok then
			if replaceMap[match] == nil then
				table.insert(entries, match)
			end
			replaceMap[match] = replaceWith
		end

		local nextInput = matches.input:sub(matches.index + match:len())
		matches = multiMatcher:exec(nextInput)
	end

	replaceMap["%C2"] = uFFFD
	table.insert(entries, "%C2")

	for _, key in entries do
		input = string.gsub(input, escapePercent(key), escapePercent(replaceMap[key])) -- inferred equivalent call
	end

	return input
end

local function decodeComponent(encodedURI)
	if type(encodedURI) ~= "string" then
		error("Expected `encodedURI` to be of type `string`, got `" .. typeof(encodedURI) .. "`")
	end

	encodedURI = encodedURI:gsub("%+", " ")

	return customDecodeURIComponent(encodedURI)
end

return decodeComponent