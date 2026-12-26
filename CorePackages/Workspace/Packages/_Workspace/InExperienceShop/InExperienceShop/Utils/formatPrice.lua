local LocalizationService = game:GetService("LocalizationService")

local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent
local NumberLocalization = require(parent.Localization).NumberLocalization

local function formatPrice(value: number?)
	local text = string.format("%.0f", value or 0)
	return NumberLocalization.localize(text, LocalizationService.RobloxLocaleId)
end

return formatPrice