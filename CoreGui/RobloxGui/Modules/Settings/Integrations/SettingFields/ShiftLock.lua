local Settings = script:FindFirstAncestor("Settings")
local CorePackages = game:GetService("CorePackages")
local UserInputService = game:GetService("UserInputService")
local userSettings = UserSettings()
local gameSettings = userSettings.GameSettings
local Players = game:GetService("Players")

local SettingsService = require(CorePackages.Workspace.Packages.SettingsService)
local ValueChangedSignal = SettingsService.ValueChangedSignal
local AvailabilitySignal = SettingsService.AvailabilitySignal
local VisibilitySignal = SettingsService.VisibilitySignal
local SettingEnum = SettingsService.SettingEnum
local Constants = require(Settings.Integrations.Constants)
local LocalPlayer = Players.LocalPlayer

local LAYOUT_ORDER = Constants.GAMESETTINGS.LAYOUT_ORDER

local byControlMode = {
	[Enum.ControlMode.MouseLockSwitch] = true,
	[Enum.ControlMode.Classic] = false,
}

local function ShiftLockValue() -- 1 equivalent call inferred from this helper
	local entry = byControlMode[gameSettings.ControlMode]
	local valueChangedSignal = ValueChangedSignal.new(entry)
	valueChangedSignal:connect(function(flag: boolean)
		local entry = byControlMode[gameSettings.ControlMode]
		if entry == flag then
			return
		end

		gameSettings.ControlMode = if flag then Enum.ControlMode.MouseLockSwitch else Enum.ControlMode.Classic
	end)
	return valueChangedSignal
end

local function ShiftLockAvailability(_, visibilitySignal)
	local function available() -- 3 equivalent calls inferred from this helper
		local v = not LocalPlayer or LocalPlayer.DevEnableMouseLock
		return UserInputService.MouseEnabled and UserInputService.KeyboardEnabled and v
	end
	local availabilitySignal = AvailabilitySignal.new(available()) -- inferred equivalent call

	availabilitySignal:connect(function(flag: boolean)
		if flag then
			visibilitySignal:set(flag)
		end
	end, true)

	if LocalPlayer then
		LocalPlayer.Changed:Connect(function(kind)
			if kind == "DevEnableMouseLock" then
				availabilitySignal:set(available()) -- inferred equivalent call
			end
		end)
	end

	UserInputService.Changed:Connect(function(kind)
		if kind == "MouseEnabled" or kind == "KeyboardEnabled" then
			availabilitySignal:set(available()) -- inferred equivalent call
		end
	end)

	return availabilitySignal
end

local onChanged = ShiftLockValue() -- inferred equivalent call

local visibilitySignal = VisibilitySignal.new(true)
local availability = ShiftLockAvailability(onChanged, visibilitySignal)

return {
	id = "shift-lock",
	field_type = SettingEnum.Toggle,
	label = "CoreScripts.InGameMenu.GameSettings.ShiftLock",
	alreadyLocalized = false,
	onChanged = onChanged,
	availability = availability,
	visibility = visibilitySignal,
	layoutOrder = LAYOUT_ORDER.ShiftLockFrame,
}