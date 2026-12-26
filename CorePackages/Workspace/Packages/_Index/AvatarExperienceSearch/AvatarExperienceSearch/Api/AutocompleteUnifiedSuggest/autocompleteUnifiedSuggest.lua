local HttpService = game:GetService("HttpService")
local LocalizationService = game:GetService("LocalizationService")

local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")
local parent = AvatarExperienceSearch.Parent

local getAutocompleteLocale = require(AvatarExperienceSearch.Utils.getAutocompleteLocale)
local FStringApisCdnUrl = require(parent.SharedFlags).FStringApisCdnUrl
local FStringAXUnifiedAutocompleteVariant = require(parent.AvatarExperienceFlags).FStringAXUnifiedAutocompleteVariant

return function(callback, p)
	local text = string.format("%sunified-autocomplete-service/v2/%s/suggest", FStringApisCdnUrl, "avatar")

	local autocompleteLocale = getAutocompleteLocale(LocalizationService.RobloxLocaleId)

	local text2 = "?prefix=" .. HttpService:UrlEncode(p) .. "&locale=" .. HttpService:UrlEncode(autocompleteLocale)

	if FStringAXUnifiedAutocompleteVariant ~= "" then
		text2 ..= "&variant=" .. HttpService:UrlEncode(FStringAXUnifiedAutocompleteVariant)
	end

	return callback(text .. text2, "GET", { timeout = 5000 })
end