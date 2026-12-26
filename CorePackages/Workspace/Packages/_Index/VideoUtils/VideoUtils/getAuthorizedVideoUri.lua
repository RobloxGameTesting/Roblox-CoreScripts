local HttpService = game:GetService("HttpService")

local function getAuthorizedVideoUri(p: string, kind: string?): string
	if kind == nil or kind == "" then
		return p
	end

	return `{p}&accessContext={HttpService:UrlEncode(kind)}`
end

return getAuthorizedVideoUri