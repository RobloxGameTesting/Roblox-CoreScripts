local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local NumberLocalization = require(parent.Localization).NumberLocalization
local LocalizationService = game:GetService("LocalizationService")

local function formatNumber(value: number?)
	local text = string.format("%.0f", value or 0)
	return NumberLocalization.localize(text, LocalizationService.RobloxLocaleId)
end

return formatNumber