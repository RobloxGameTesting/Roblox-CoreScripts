local Settings = script:FindFirstAncestor("Settings")
local CorePackages = game:GetService("CorePackages")
local userSettings = UserSettings()
local gameSettings = userSettings.GameSettings
local GuiService = game:GetService("GuiService")

local SettingsService = require(CorePackages.Workspace.Packages.SettingsService)
local ValueChangedSignal = SettingsService.ValueChangedSignal
local AvailabilitySignal = SettingsService.AvailabilitySignal
local SettingEnum = SettingsService.SettingEnum
local Constants = require(Settings.Integrations.Constants)
local Utils = require(Settings.Integrations.Utils)

local LAYOUT_ORDER = Constants.GAMESETTINGS.LAYOUT_ORDER

local function FullScreenValue()
	local valueChangedSignal = ValueChangedSignal.new(gameSettings:InFullScreen())

	valueChangedSignal:connect(function(p)
		local result = gameSettings:InFullScreen()
		if p == result then
			return
		end
		GuiService:ToggleFullscreen()
	end, true)

	gameSettings.FullscreenChanged:Connect(function(p)
		valueChangedSignal:set(p)
	end)

	return valueChangedSignal
end

local onChanged = FullScreenValue()

local function initAvailability(): boolean -- 1 equivalent call inferred from this helper
	return Utils.getDeviceType() == Utils.DeviceTypes.Desktop or Utils.getDeviceType() == Utils.DeviceTypes.Unknown
end

local availabilitySignal = AvailabilitySignal.new(initAvailability()) -- inferred equivalent call

return {
	id = "fullscreen",
	field_type = SettingEnum.Toggle,
	label = "CoreScripts.InGameMenu.GameSettings.FullScreen",
	layoutOrder = LAYOUT_ORDER.FullScreenFrame,
	onChanged = onChanged,
	alreadyLocalized = false,
	availability = availabilitySignal,
}