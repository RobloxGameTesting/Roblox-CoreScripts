local Settings = script:FindFirstAncestor("Settings")
local CorePackages = game:GetService("CorePackages")
local userSettings = UserSettings()
local gameSettings = userSettings.GameSettings

local SettingsService = require(CorePackages.Workspace.Packages.SettingsService)
local ValueChangedSignal = SettingsService.ValueChangedSignal
local SettingEnum = SettingsService.SettingEnum
local Constants = require(Settings.Integrations.Constants)

local LAYOUT_ORDER = Constants.GAMESETTINGS.LAYOUT_ORDER

local function ReducedMotionValue() -- 1 equivalent call inferred from this helper
	local reducedMotion = gameSettings.ReducedMotion
	local valueChangedSignal = ValueChangedSignal.new(reducedMotion)

	valueChangedSignal:connect(function(reducedMotion: boolean)
		local reducedMotion2 = gameSettings.ReducedMotion
		if reducedMotion2 == reducedMotion then
			return
		end

		gameSettings.ReducedMotion = reducedMotion
	end)

	return valueChangedSignal
end

return {
	id = "reduced-motion",
	field_type = SettingEnum.Toggle,
	label = "CoreScripts.InGameMenu.GameSettings.ReduceMotionLabel",
	description = "CoreScripts.InGameMenu.GameSettings.ReduceMotionDescription",
	alreadyLocalized = false,
	onChanged = ReducedMotionValue(), -- inferred equivalent call
	layoutOrder = LAYOUT_ORDER.ReducedMotionFrame,
}