local HttpService = game:GetService("HttpService")

local function enc(value): string
	return HttpService:JSONEncode(value)
end

local function dec(json)
	return HttpService:JSONDecode(json)
end

return { enc = enc, dec = dec }