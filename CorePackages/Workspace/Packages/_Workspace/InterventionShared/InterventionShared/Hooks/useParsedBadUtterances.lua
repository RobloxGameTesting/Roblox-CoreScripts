local InterventionShared = script:FindFirstAncestor("InterventionShared")
local parent = InterventionShared.Parent

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local Cryo = require(parent.Cryo)

local LocalizationService = game:GetService("LocalizationService")
local Localization = require(parent.RobloxAppLocales).Localization
local localization = Localization.new(LocalizationService.RobloxLocaleId)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local Types = require(InterventionShared.Utils.Types)

local function useParsedBadUtterances(items, p)
	local labelTranslationKey = if p then p.labelTranslationKey else nil
	local shouldAddPlayerName = if p then p.shouldAddPlayerName else nil

	local list = {}
	local textsByLabelTranslationKey = {}

	if labelTranslationKey and labelTranslationKey ~= "" then
		textsByLabelTranslationKey[labelTranslationKey] = "Feature.NotApproved." .. labelTranslationKey
	end

	for _, item in items do
		local utteranceText = item.utteranceText

		local v
		if LocalPlayer and shouldAddPlayerName then
			v = localization:Format("Feature.InExperienceIntervention.Label.Player", {
				username = LocalPlayer.Name,
				evidence = utteranceText,
			})
		else
			v = utteranceText
		end

		table.insert(list, v)

		textsByLabelTranslationKey[item.labelTranslationKey] = "Feature.NotApproved." .. item.labelTranslationKey
	end

	local localization2 = useLocalization(textsByLabelTranslationKey)

	local set = {}
	for k, _ in textsByLabelTranslationKey do
		local entry = localization2[k]

		if entry and entry ~= "" then
			set[entry] = true
		end
	end

	return {
		textItems = Cryo.List.reverse(list),
		abuseTypes = Cryo.Dictionary.keys(set),
	}
end

return useParsedBadUtterances