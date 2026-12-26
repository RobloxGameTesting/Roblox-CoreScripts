local ContentProvider = game:GetService("ContentProvider")

local function parseBaseUrlInformation()
	local baseUrl = ContentProvider.BaseUrl

	if baseUrl:sub(#baseUrl) == "/" then
		baseUrl = baseUrl:sub(1, #baseUrl - 1)
	end

	local _, finish = baseUrl:find("://")

	assert(type(finish) == "number", "Expected schemeEnd to be a number")

	local start, finish2 = baseUrl:find("%.", finish + 1)
	assert(type(start) == "number", "Expected prefixIndex to be a number")
	assert(type(finish2) == "number", "Expected prefixEnd to be a number")

	local text = baseUrl:sub(finish + 1, start - 1)

	local baseUrlText = baseUrl:sub(finish2 + 1)

	return baseUrl, text, baseUrlText
end

local _, _, text = parseBaseUrlInformation()

return function(value: string): string
	assert(type(value) == "string", "siteName must be a string")
	return string.format("https://%s.%s", value, text)
end