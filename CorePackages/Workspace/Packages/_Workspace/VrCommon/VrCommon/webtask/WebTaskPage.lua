local VrCommon = script:FindFirstAncestor("VrCommon")
local parent = VrCommon.Parent

local Url = require(parent.Http).Url
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local pages = { AccountInfo = UrlBuilder.static.settings.account }

local function toReturnPath(text: string, wwwUrl: string): string? -- 1 equivalent call inferred from this helper
	if string.sub(text, 1, #wwwUrl) ~= wwwUrl then
		return nil
	end
	return "/" .. string.sub(text, #wwwUrl + 1)
end

local function getReturnPath(key: string)
	local page = pages[key]
	if page then
		return toReturnPath(page(), Url.WWW_URL) -- inferred equivalent call
	end
	return nil
end

return {
	AccountInfo = "AccountInfo",
	getReturnPath = getReturnPath,
	PAGES = pages,
	toReturnPath = toReturnPath,
}