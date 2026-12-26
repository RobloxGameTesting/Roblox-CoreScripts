local Settings = script:FindFirstAncestor("Settings")
local CorePackages = game:GetService("CorePackages")
local userSettings = UserSettings()
local gameSettings = userSettings.GameSettings

local SettingsService = require(CorePackages.Workspace.Packages.SettingsService)
local ValueChangedSignal = SettingsService.ValueChangedSignal
local AvailabilitySignal = SettingsService.AvailabilitySignal
local SettingEnum = SettingsService.SettingEnum
local Constants = require(Settings.Integrations.Constants)

local LAYOUT_ORDER = Constants.GAMESETTINGS.LAYOUT_ORDER

local function CameraInvertedValue() -- 1 equivalent call inferred from this helper
	local valueChangedSignal = ValueChangedSignal.new(gameSettings.CameraYInverted)

	valueChangedSignal:connect(function(cameraYInverted: boolean)
		local cameraYInverted2 = gameSettings.CameraYInverted
		if cameraYInverted2 == cameraYInverted then
			return
		end
		gameSettings.CameraYInverted = cameraYInverted
	end, true)

	return valueChangedSignal
end

local function CameraInvertedAvailability() -- 1 equivalent call inferred from this helper
	local availabilitySignal = AvailabilitySignal.new(gameSettings.IsUsingCameraYInverted)

	gameSettings.Changed:Connect(function(kind)
		if kind == "IsUsingCameraYInverted" then
			availabilitySignal:set(gameSettings.IsUsingCameraYInverted)
		end
	end)

	return availabilitySignal
end

return {
	id = "camera-inverted",
	field_type = SettingEnum.Toggle,
	label = "CoreScripts.InGameMenu.GameSettings.InvertedCamera",
	alreadyLocalized = false,
	onChanged = CameraInvertedValue(), -- inferred equivalent call
	availability = CameraInvertedAvailability(), -- inferred equivalent call
	layoutOrder = LAYOUT_ORDER.CameraInvertedFrame,
}