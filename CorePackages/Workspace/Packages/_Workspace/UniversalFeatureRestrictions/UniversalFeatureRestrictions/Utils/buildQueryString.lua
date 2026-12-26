local HttpService = game:GetService("HttpService")

local function buildQueryString(items): string
	local texts = {}
	for k, item in pairs(items) do
		table.insert(
			texts,
			string.format("%s=%s", HttpService:UrlEncode(tostring(k)), HttpService:UrlEncode(tostring(item)))
		)
	end

	return #texts == 0 and "" or "?" .. table.concat(texts, "&")
end

return buildQueryString