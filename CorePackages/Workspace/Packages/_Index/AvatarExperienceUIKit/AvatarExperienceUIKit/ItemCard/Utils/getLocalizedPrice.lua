local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local NumberLocalization = require(parent.Localization).NumberLocalization
local LocalizationService = game:GetService("LocalizationService")

local function getLocalizedPrice(value: number)
	local text = string.format("%.0f", value or 0)
	return NumberLocalization.localize(text, LocalizationService.RobloxLocaleId)
end

return getLocalizedPrice