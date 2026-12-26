local CorePackages = game:GetService("CorePackages")
local LocalizationService = game:GetService("LocalizationService")

local NumberLocalization = require(CorePackages.Workspace.Packages.Localization).NumberLocalization
local RoundingBehaviour = require(CorePackages.Workspace.Packages.Localization).RoundingBehaviour

return function(value)
	if value == nil then
		return "-"
	elseif type(value) == "number" then
		if tostring(value):len() >= 7 then
			return NumberLocalization.abbreviate(value, LocalizationService.RobloxLocaleId, RoundingBehaviour.Truncate)
		end
		return NumberLocalization.localize(value, LocalizationService.RobloxLocaleId)
	end

	return tostring(value)
end