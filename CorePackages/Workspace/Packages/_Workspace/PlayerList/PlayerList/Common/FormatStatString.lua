local LocalizationService = game:GetService("LocalizationService")

local parent = script.Parent.Parent
local parent2 = parent.Parent
local Localization = require(parent2.Localization)

local NumberLocalization = Localization.NumberLocalization
local RoundingBehaviour = Localization.RoundingBehaviour

return function(value)
	if value == nil then
		return "-"
	elseif type(value) == "number" then
		if tostring(value):len() >= 7 then
			return NumberLocalization.abbreviate(
				value,
				LocalizationService.RobloxLocaleId,
				RoundingBehaviour.Truncate
			)
		end
		return NumberLocalization.localize(value, LocalizationService.RobloxLocaleId)
	end

	return tostring(value)
end