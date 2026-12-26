local LocalizationService = game:GetService("LocalizationService")

local function formatUpdatedDate(value: string?)
	if value == nil or value == "" then
		return nil
	end

	local dateTime = DateTime.fromIsoDate(value)
	if dateTime == nil then
		return value
	end

	return dateTime:FormatLocalTime("ll", LocalizationService.RobloxLocaleId)
end

return formatUpdatedDate