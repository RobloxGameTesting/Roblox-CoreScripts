local LocalizationService = game:GetService("LocalizationService")

local function formatDate(text: string, object): (string, number)
	local now = DateTime.now()
	local robloxLocaleId = LocalizationService.RobloxLocaleId

	local text2 = object:ToLocalTime().Year > now:ToLocalTime().Year and "ll" or "ddd, MMM DD"

	return text:gsub("{date}", object:FormatLocalTime(text2, robloxLocaleId))
		:gsub("{time}", object:FormatLocalTime("LT", robloxLocaleId))
end

return formatDate