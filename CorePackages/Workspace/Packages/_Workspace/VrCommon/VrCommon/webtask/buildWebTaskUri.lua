local HttpService = game:GetService("HttpService")

local function buildWebTaskUri(p: string): string
	return `ovrweb://webtask?uri={HttpService:UrlEncode(p)}`
end

return buildWebTaskUri