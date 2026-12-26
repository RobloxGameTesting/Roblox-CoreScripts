local LocalizationService = game:GetService("LocalizationService")

local function formatTimeoutEndTime(kind: string?, value: string?)
	if not kind or kind == "" then
		return nil
	end

	local success, result = pcall(function()
		return DateTime.fromIsoDate(kind)
	end)

	if not success or not result then
		return nil
	end

	local robloxLocaleId = LocalizationService.RobloxLocaleId
	return result:FormatLocalTime(value or "M/D, LT", robloxLocaleId)
end

return formatTimeoutEndTime