local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local User = require(AuthCommon.Thunks.User)

local default = require(parent.LinkingProtocol).LinkingProtocol.default

local PreAuthDeepLinkMap = require(script.Parent.PreAuthDeepLinkMap)

local FFlagEnablePreAuthDeepLinkHandler = require(AuthCommon.Flags.FFlagEnablePreAuthDeepLinkHandler)

local function parseQueryParams(text: string)
	local queryParams = {}
	local _, finish = string.find(text, "?")

	if not finish then
		return queryParams
	end

	local text2 = string.sub(text, finish + 1)

	for text3 in string.gmatch(text2, "[^&]+") do
		local text4, match = string.match(text3, "([^=]+)=?(.*)")
		if text4 then
			queryParams[string.lower(text4)] = match or ""
		end
	end

	return queryParams
end

local function matchesPattern(pattern: string, text: string): boolean -- 2 equivalent calls inferred from this helper
	return string.match(text, pattern) ~= nil
end

local function userIsAuthenticated(): boolean -- 1 equivalent call inferred from this helper
	return User.fromLocalStorage().userId ~= -1
end

local function isPreauthDeeplink(text: string): boolean
	if not text or text == "" then
		return false
	end

	local text2 = string.lower(text)

	for _, preAuthDeepLink in ipairs(PreAuthDeepLinkMap) do
		if matchesPattern(preAuthDeepLink.regexPattern, text2) then -- inferred equivalent call
			return true
		end
	end

	return false
end

local function firePreauthDeeplink(text: string, p)
	if not text or text == "" then
		return nil
	end

	local text2 = string.lower(text)
	local userIsAuthenticated2 = userIsAuthenticated() -- inferred equivalent call

	for _, preAuthDeepLink in ipairs(PreAuthDeepLinkMap) do
		if matchesPattern(preAuthDeepLink.regexPattern, text2) then -- inferred equivalent call
			if preAuthDeepLink.preauthOnly and userIsAuthenticated2 then
				return nil
			end

			local queryParams = parseQueryParams(text)
			return preAuthDeepLink.handler(queryParams, p)
		end
	end

	return nil
end

local function registerPatterns()
	for _, preAuthDeepLink in ipairs(PreAuthDeepLinkMap) do
		local text = preAuthDeepLink.regexPattern:gsub("%%", "\\")
		default:registerURL(text)
	end
end

if FFlagEnablePreAuthDeepLinkHandler then
	registerPatterns()
end

return {
	isPreauthDeeplink = isPreauthDeeplink,
	firePreauthDeeplink = firePreauthDeeplink,
}