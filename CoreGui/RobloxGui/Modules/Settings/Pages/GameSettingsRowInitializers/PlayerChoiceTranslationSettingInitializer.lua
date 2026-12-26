local LocalizationService = game:GetService("LocalizationService")
local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Utility = require(RobloxGui.Modules.Settings.Utility)
local Localization = require(CorePackages.Workspace.Packages.InExperienceLocales).Localization

local list = {
	"On",
	"Off",
}

return function(state, p, callback)
	local localization = Localization.new(LocalizationService.RobloxLocaleId)

	local formatted = localization:Format("Translation.PlayerChoiceSettings.GameSettings.PlayerChoiceSettingLabel")
	local localizationFormatted = localization:Format("Translation.PlayerChoiceSettings.GameSettings.PlayerChoiceSettingDescription")

	local v = if LocalizationService:GetIsLoadingInternalTranslations() then 1 else 2
	state.PlayerChoiceTranslationFrame, state.PlayerChoiceSettingLabel, state.PlayerChoiceSettingMode = Utility:AddNewRow(
		state,
		formatted,
		"Selector",
		list,
		v,
		nil,
		localizationFormatted
	)
	state.PlayerChoiceTranslationFrame.LayoutOrder = p.PlayerChoiceTranslationFrame

	state.PlayerChoiceSettingMode.IndexChanged:connect(
		function(p)
			local flag = p == 1

			LocalizationService:IsLoadingInternalTranslationsSettingChanged(flag)
			callback("player_choice_translation", v == 1, flag)
		end
	)

	return state.PlayerChoiceTranslationFrame, state.PlayerChoiceSettingLabel, state.PlayerChoiceSettingMode
end