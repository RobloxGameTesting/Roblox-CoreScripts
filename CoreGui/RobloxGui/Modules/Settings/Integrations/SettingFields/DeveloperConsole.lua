local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Settings = script:FindFirstAncestor("Settings")

local PlayerPermissionsModule = require(RobloxGui.Modules.PlayerPermissionsModule)
local Constants = require(Settings.Integrations.Constants)
local SettingsService = require(CorePackages.Workspace.Packages.SettingsService)
local ValueChangedSignal = SettingsService.ValueChangedSignal
local AvailabilitySignal = SettingsService.AvailabilitySignal
local SettingEnum = SettingsService.SettingEnum
local DevConsoleMaster = require(script.Parent.Parent.Parent.Parent.DevConsoleMaster)

local LAYOUT_ORDER = Constants.GAMESETTINGS.LAYOUT_ORDER

local function DeveloperConsoleValue() -- 1 equivalent call inferred from this helper
	local valueChangedSignal = ValueChangedSignal.new()

	valueChangedSignal:connect(function()
		if DevConsoleMaster then
			DevConsoleMaster:SetVisibility(true)

			local SettingsHub = require(script.Parent.Parent.Parent.SettingsHub)
			if SettingsHub then
				SettingsHub:SetVisibility(false)
			end
		end
	end)

	return valueChangedSignal
end

local function DeveloperConsoleAvailability()
	local availabilitySignal = AvailabilitySignal.new(false)

	if RunService:IsStudio() then
		availabilitySignal:set(true)
	else
		spawn(function()
			local canPlayerManagePlaceAsync = PlayerPermissionsModule.CanPlayerManagePlaceAsync(Players.LocalPlayer)
			availabilitySignal:set(canPlayerManagePlaceAsync)
		end)
	end

	return availabilitySignal
end

local onActivated = DeveloperConsoleValue() -- inferred equivalent call

local availability = DeveloperConsoleAvailability()

return {
	field_type = SettingEnum.TextButton,
	id = "developer-console",
	onActivated = onActivated,
	label = "CoreScripts.InGameMenu.GameSettings.DeveloperConsole",
	text = "CoreScripts.InGameMenu.GameSettings.Open",
	layoutOrder = LAYOUT_ORDER.DeveloperConsoleButton,
	alreadyLocalized = false,
	availability = availability,
}