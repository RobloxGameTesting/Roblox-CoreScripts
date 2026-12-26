local LocalizationService = game:GetService("LocalizationService")

local parent = script.Parent
local parent2 = parent.Parent

local Localization = require(parent2.InExperienceLocales).Localization

local localization = Localization.new(LocalizationService.RobloxLocaleId)

local RobloxTranslator = {}

function RobloxTranslator:FormatByKey(p, p2)
	return localization:Format(p, p2)
end

function RobloxTranslator:FormatByKeyForLocale(p, p2, p3)
	local localization = Localization.new(p2)
	return localization:Format(p, p3)
end

return RobloxTranslator