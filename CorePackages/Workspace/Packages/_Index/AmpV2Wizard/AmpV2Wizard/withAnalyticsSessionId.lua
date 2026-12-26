local HttpService = game:GetService("HttpService")

local function withAnalyticsSessionId(text: string, kind: string?): string
	if kind == nil or kind == "" then
		return text
	end

	local start = string.find(text, "#", 1, true)
	local text2 = if start ~= nil then string.sub(text, 1, start - 1) else text
	local text3 = if start ~= nil then string.sub(text, start) else ""
	if string.match(text2, "[?&]analyticsSessionId=") ~= nil then
		return text
	end
	local text4 = string.find(text2, "?", 1, true) ~= nil and "&" or "?"
	return `{text2}{text4}analyticsSessionId={HttpService:UrlEncode(kind)}{text3}`
end

return withAnalyticsSessionId