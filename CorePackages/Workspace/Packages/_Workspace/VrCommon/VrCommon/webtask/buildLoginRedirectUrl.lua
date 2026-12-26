local HttpService = game:GetService("HttpService")

local VrCommon = script:FindFirstAncestor("VrCommon")
local parent = VrCommon.Parent

local Url = require(parent.Http).Url

local function isSameSitePath(text: string): boolean -- 1 equivalent call inferred from this helper
	return string.sub(text, 1, 1) == "/"
		and string.find(string.sub(text, 2, 2), "[/\\]") == nil
		and string.find(text, "[%s%c]") == nil
end

local function buildLoginRedirectUrl(text: string, p: string, p2: number): string
	if not isSameSitePath(text) then -- inferred equivalent call
		error("buildLoginRedirectUrl: returnPath must be a same-site relative path", 2)
	end

	local text2 = table.concat({
		`at={HttpService:UrlEncode(p)}`,
		`returnUrl={HttpService:UrlEncode(text)}`,
		`tuid={HttpService:UrlEncode(tostring(p2))}`,
	}, "&")
	return `{Url.WWW_URL}login-redirect/v2?{text2}`
end

return buildLoginRedirectUrl