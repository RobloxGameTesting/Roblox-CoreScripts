local ContentProvider = game:GetService("ContentProvider")

local function parseBaseUrlInformation()
	local baseUrl = ContentProvider.BaseUrl

	if baseUrl:sub(#baseUrl) ~= "/" then
		baseUrl ..= "/"
	end

	local _, finish = baseUrl:find("://")

	local start, finish2 = baseUrl:find("%.", finish + 1)
	local text = baseUrl:sub(finish + 1, start - 1)

	local baseUrlText = baseUrl:sub(finish2 + 1)

	return baseUrl, text, baseUrlText
end

local _, _, text = parseBaseUrlInformation()

return function(p): string
	return string.format("https://%s.%s", p, text)
end