local GenericChallenges = script:FindFirstAncestor("GenericChallenges")
local parent = GenericChallenges.Parent

local LocalizationService = game:GetService("LocalizationService")
local Localization = require(parent.RobloxAppLocales).Localization
local localizeStrings = require(parent.Localization).localizeStrings

return function(p: string?)
	local title = "Feature.AccountSettings.Heading.Tab.Security"
	if p ~= nil then
		title = p
	end
	return localizeStrings(Localization.new(LocalizationService.RobloxLocaleId), { title = title }).title
end