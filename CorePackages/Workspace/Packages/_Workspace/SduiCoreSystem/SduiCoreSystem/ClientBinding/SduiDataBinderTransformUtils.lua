local LocalizationService = game:GetService("LocalizationService")

local function snakeToCamel(text: string): (string, number)
	return text:gsub("_(%l)", function(text)
		return text:upper()
	end)
end

local function protobufTimestampToLocalTimeString(p)
	if p == nil then
		return nil
	end

	if p.seconds then
		local dateTime = DateTime.fromUnixTimestamp(p.seconds)
		return dateTime:FormatLocalTime("ll", LocalizationService.RobloxLocaleId)
	end

	return tostring(p)
end

return {
	snakeToCamel = snakeToCamel,
	protobufTimestampToLocalTimeString = protobufTimestampToLocalTimeString,
}