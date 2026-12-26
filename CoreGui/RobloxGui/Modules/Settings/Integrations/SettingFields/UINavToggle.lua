local Settings = script:FindFirstAncestor("Settings")
local CorePackages = game:GetService("CorePackages")
local UserInputService = game:GetService("UserInputService")
local userSettings = UserSettings()
local gameSettings = userSettings.GameSettings

local SettingsService = require(CorePackages.Workspace.Packages.SettingsService)
local ValueChangedSignal = SettingsService.ValueChangedSignal
local AvailabilitySignal = SettingsService.AvailabilitySignal
local SettingEnum = SettingsService.SettingEnum
local Constants = require(Settings.Integrations.Constants)

local LAYOUT_ORDER = Constants.GAMESETTINGS.LAYOUT_ORDER

local function UINavValue() -- 1 equivalent call inferred from this helper
	local valueChangedSignal = ValueChangedSignal.new(gameSettings.UiNavigationKeyBindEnabled)

	valueChangedSignal:connect(function(uiNavigationKeyBindEnabled)
		local uiNavigationKeyBindEnabled2 = gameSettings.UiNavigationKeyBindEnabled
		if uiNavigationKeyBindEnabled2 == uiNavigationKeyBindEnabled then
			return
		end

		gameSettings.UiNavigationKeyBindEnabled = uiNavigationKeyBindEnabled
	end)

	return valueChangedSignal
end

local function UINavAvailability() -- 1 equivalent call inferred from this helper
	local availabilitySignal = AvailabilitySignal.new(UserInputService.KeyboardEnabled)

	UserInputService:GetPropertyChangedSignal("KeyboardEnabled"):Connect(function()
		availabilitySignal:set(UserInputService.KeyboardEnabled)
	end)

	return availabilitySignal
end

return {
	id = "ui-nav-toggle",
	field_type = SettingEnum.Toggle,
	label = "CoreScripts.InGameMenu.GameSettings.UINavToggle",
	description = "CoreScripts.InGameMenu.GameSettings.UINavToggleDescription",
	alreadyLocalized = false,
	onChanged = UINavValue(), -- inferred equivalent call
	availability = UINavAvailability(), -- inferred equivalent call
	layoutOrder = LAYOUT_ORDER.UiNavigationKeyBindEnabledFrame,
}