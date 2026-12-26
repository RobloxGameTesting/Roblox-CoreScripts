local LocalizationService = game:GetService("LocalizationService")

local parent = script.Parent
local parent2 = parent.Parent

local function translate(p: string)
	local localization = require(parent2.InExperienceLocales).Localization
	return localization.new(LocalizationService.RobloxLocaleId):Format(p)
end

return translate