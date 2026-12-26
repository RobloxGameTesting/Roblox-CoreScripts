local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")
local parent = AvatarExperienceSearch.Parent

local LocalizationContext = require(parent.Localization).LocalizationContext

local function getAutocompleteLocale(p: string?)
	local baseLanguage = if p then LocalizationContext.getBaseLanguage(p) else nil
	if baseLanguage == nil or baseLanguage == "en" then
		return "en"
	end
	return baseLanguage .. "," .. "en"
end

return getAutocompleteLocale