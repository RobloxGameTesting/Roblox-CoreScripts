local Settings = script:FindFirstAncestor("Settings")
local CorePackages = game:GetService("CorePackages")
local userSettings = UserSettings()
local gameSettings = userSettings.GameSettings
local CachedPolicyService = require(CorePackages.Workspace.Packages.CachedPolicyService)

local SettingsService = require(CorePackages.Workspace.Packages.SettingsService)
local ValueChangedSignal = SettingsService.ValueChangedSignal
local AvailabilitySignal = SettingsService.AvailabilitySignal
local SettingEnum = SettingsService.SettingEnum
local Constants = require(Settings.Integrations.Constants)

local LAYOUT_ORDER = Constants.GAMESETTINGS.LAYOUT_ORDER

local function PerfStatsValue()
	local valueChangedSignal = ValueChangedSignal.new(gameSettings.PerformanceStatsVisible)

	valueChangedSignal:connect(function(performanceStatsVisible)
		local performanceStatsVisible2 = gameSettings.PerformanceStatsVisible
		if performanceStatsVisible2 == performanceStatsVisible then
			return
		end

		gameSettings.PerformanceStatsVisible = performanceStatsVisible
	end)

	gameSettings.PerformanceStatsVisibleChanged:Connect(function()
		valueChangedSignal:set(gameSettings.PerformanceStatsVisible)
	end)

	return valueChangedSignal
end

local availabilitySignal = AvailabilitySignal.new(not CachedPolicyService:IsSubjectToChinaPolicies())

return {
	id = "perf-stats",
	field_type = SettingEnum.Toggle,
	alreadyLocalized = false,
	label = "CoreScripts.InGameMenu.GameSettings.ShowPerfStats",
	onChanged = PerfStatsValue(),
	availability = availabilitySignal,
	layoutOrder = LAYOUT_ORDER.PerformanceStatsFrame,
}