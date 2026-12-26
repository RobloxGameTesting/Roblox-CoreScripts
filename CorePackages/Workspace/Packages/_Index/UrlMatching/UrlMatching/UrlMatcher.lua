local parent = script.Parent
local parent2 = parent.Parent

local matchAllRegex = require(script.Parent.matchAllRegex)
local Cryo = require(parent2.Cryo)
local RegExp = require(parent2.RegExp)

local StringUtilities = require(parent2.StringUtilities)
local StringTrim = StringUtilities.StringTrim

local Regex = require(script.Parent.Regex)
local Types = require(script.Parent.Types)
local Constants = require(script.Parent.Constants)

local options = {
	protocolPatterns = { "https?" },
	protocolStrict = false,
	subdomainPatterns = { "www" },
	subdomainStrict = true,
	domainsPatterns = { Constants.ANY_DOMAIN_PATTERN },
	pathPatterns = nil,
	trimPunctuation = false,
}

local UrlMatcher = {}
UrlMatcher.__index = UrlMatcher

function UrlMatcher.new(options2)
	local union = Cryo.Dictionary.union(options, options2 or {})

	local text = Regex.oneOf(union.protocolPatterns) .. Regex.COLON .. Regex.SLASH .. Regex.SLASH
	local one = Regex.oneOf({ Regex.negativeLookbehind(Regex.ALPHANUMERIC), text })
	local negativeLookahead = Regex.negativeLookahead(text)

	local text2 = Regex.oneOf(union.subdomainPatterns) .. Regex.DOT
	local one2 = Regex.oneOf(union.domainsPatterns)

	local one3 = if union.pathPatterns ~= nil then Regex.oneOf(union.pathPatterns) else ""
	local text3 = Regex.zeroOrMore({
		Regex.SLASH .. Regex.oneOrMore(negativeLookahead .. Constants.PATH_CHAR),
	}) .. Regex.zeroOrOneOf(Regex.SLASH)

	local zeroOrOne = Regex.zeroOrOneOf(Regex.QUESTION .. Regex.zeroOrMore(negativeLookahead .. Constants.QUERY_CHAR))
	local zeroOrOne2 = Regex.zeroOrOneOf(Regex.HASH .. Regex.zeroOrMore(negativeLookahead .. Constants.FRAGMENT_CHAR))

	local one4 = Regex.oneOf({
		Regex.lookahead(text),
		Regex.negativeLookahead(Regex.ALPHANUMERIC),
		Regex.STRING_END,
	})

	local text4 = Regex.capture(if union.protocolStrict then text else one) .. Regex.capture(
		if union.subdomainStrict then Regex.oneOf(text2) else Regex.zeroOrOneOf(text2)
	) .. Regex.capture(one2) .. Regex.capture(Regex.capture(one3) .. text3) .. Regex.capture(zeroOrOne) .. Regex.capture(zeroOrOne2) .. one4
	local self = {
		_urlPattern = RegExp(text4, "m"),
		_trimPunctuation = union.trimPunctuation,
		match = UrlMatcher.match,
	}
	setmetatable(self, UrlMatcher)
	return self
end

function UrlMatcher.default()
	return UrlMatcher.new(options)
end

function UrlMatcher:match(text: string)
	local result = {}
	local foundEndIndex = 0
	local success, result2 = pcall(function()
		local result2 = matchAllRegex(text:lower(), self._urlPattern)
		for _, v in result2 do
			local startIndex = foundEndIndex + v.index
			local endIndex = startIndex + #v.matchedText - 1
			foundEndIndex = endIndex
			if self._trimPunctuation and not v.matchedText:match("%b()$") then
				local matchedText = StringTrim(v.matchedText, "%?%.%!%,%;%:%(%)", { right = true })
				if matchedText ~= v.matchedText then
					v = matchAllRegex(matchedText, self._urlPattern)[1]
				end
				endIndex = startIndex + #matchedText - 1
			end

			local v2, v3, domain, v4, matchedPath, v5, v6 = unpack(v.capturedGroups)
			local fullText = text:sub(startIndex, endIndex)
			local sum = #v2 + 1 + #v3 + #domain
			local sum2 = sum + #v4
			local sum3 = sum2 + #v5
			local path = fullText:sub(sum, sum2 - 1)
			local text2 = fullText:sub(sum2, sum3 - 1)
			local text3 = fullText:sub(sum3, sum3 + #v6 - 1)

			table.insert(result, {
				startIndex = startIndex,
				endIndex = endIndex,
				matchedPath = matchedPath,
				url = {
					fullText = fullText,
					protocol = StringTrim(v2, ":/", { right = true }),
					subdomain = StringTrim(v3, ".", { right = true }),
					domain = domain,
					path = path,
					query = if text2 ~= "" then StringTrim(text2, "?", { left = true }) else nil,
					fragment = if text3 ~= "" then StringTrim(text3, "#", { left = true }) else nil,
				},
			})
		end
		return result
	end)

	if not success then
		warn("UrlMatcher:match failed: " .. tostring(result2))
		return {}
	end

	return result2 or {}
end

return UrlMatcher