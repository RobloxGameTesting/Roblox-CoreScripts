local Settings = script:FindFirstAncestor("Settings")
local CorePackages = game:GetService("CorePackages")
local userSettings = UserSettings()
local gameSettings = userSettings.GameSettings

local SettingsService = require(CorePackages.Workspace.Packages.SettingsService)
local ValueChangedSignal = SettingsService.ValueChangedSignal
local SettingEnum = SettingsService.SettingEnum
local Constants = require(Settings.Integrations.Constants)

local LAYOUT_ORDER = Constants.GAMESETTINGS.LAYOUT_ORDER
local config = {
	ON = true,
	OFF = false,
}

local config2 = {
	MAX = 1,
	MIN = 0,
}

local function HapticValue()
	local function _(): boolean
		return gameSettings.HapticStrength ~= 0
	end

	local valueChangedSignal = ValueChangedSignal.new(if gameSettings.HapticStrength == config2.MIN then config.OFF else config.ON)
	valueChangedSignal:connect(function(flag: boolean)
		local v = if gameSettings.HapticStrength == config2.MIN then config.OFF else config.ON

		if v == flag then
			return
		end
		gameSettings.HapticStrength = if flag == true then 1 else 0
	end)

	return valueChangedSignal
end

return {
	id = "haptics",
	field_type = SettingEnum.Toggle,
	label = "CoreScripts.InGameMenu.GameSettings.Haptics",
	layoutOrder = LAYOUT_ORDER.HapticsFrame,
	onChanged = HapticValue(),
	alreadyLocalized = false,
}