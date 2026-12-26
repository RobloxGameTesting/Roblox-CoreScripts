local CorePackages = game:GetService("CorePackages")
local Localization = require(CorePackages.Workspace.Packages.RobloxAppLocales).Localization

local localization
local success, result = pcall(function()
	return game:GetService("LocalizationService").RobloxLocaleId
end)

local LocalizedStrings = {}

function LocalizedStrings:LocStringUA(p)
	if success and not localization then
		localization = Localization.new(result)
	else
		localization = Localization.new("en-us")
	end

	local str = localization.localizationContext:getString(result, p) or p

	return str
end

return LocalizedStrings