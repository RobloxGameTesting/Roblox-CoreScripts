local Chrome = script:FindFirstAncestor("Chrome")

local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagKeepSideSheetOpenBesideMenu = SharedFlags.FFlagKeepSideSheetOpenBesideMenu

local Service = require(Chrome.Service)
local CommonIcon = require(Chrome.Integrations.CommonIcon)
local AppCommonLib = require(CorePackages.Workspace.Packages.AppCommonLib)
local Signal = AppCommonLib.Signal

local Chrome2 = require(CorePackages.Workspace.Packages.Chrome)
local SideSheetOpenBehavior = Chrome2.Enums.SideSheetOpenBehavior
local SideSheetPlacement = Chrome2.Enums.SideSheetPlacement

local ChromeUtils = require(Chrome.ChromeShared.Service.ChromeUtils)
local MappedSignal = ChromeUtils.MappedSignal
local InGameMenuIntegrationUtils = require(Chrome.Integrations.Pages.InGameMenuIntegrationUtils)
local FFlagStandardizeSafetyIcon = SharedFlags.FFlagStandardizeSafetyIcon

local isName = false
local signal = Signal.new()
local mappedSignal = MappedSignal.new(signal, function()
	return isName
end)

task.defer(function()
	local SettingsHub = require(RobloxGui.Modules.Settings.SettingsHub)
	SettingsHub.CurrentPageSignal:connect(function(name)
		isName = name == SettingsHub.Instance.ReportAbusePage.Page.Name
		signal:fire()
	end)
end)

return Service:register({
	initialAvailability = Service.AvailabilitySignal.Available,
	id = "trust_and_safety",
	label = "CoreScripts.InGameMenu.QuickActions.Report",
	sideSheetPlacement = SideSheetPlacement.AboveFold,
	sideSheetOpenBehavior = if FFlagKeepSideSheetOpenBesideMenu then SideSheetOpenBehavior.MenuBesideSheet else nil,
	activated = function(_)
		if FFlagKeepSideSheetOpenBesideMenu then
			InGameMenuIntegrationUtils.toggleIGMPage("ReportAbusePage", isName)
			return
		end
		local SettingsHub = require(RobloxGui.Modules.Settings.SettingsHub)
		if SettingsHub:GetVisibility() then
			if isName then
				SettingsHub:SetVisibility(false)
			else
				SettingsHub:SwitchToPage(SettingsHub.Instance.ReportAbusePage, true)
			end
		else
			SettingsHub:SetVisibility(true, false, SettingsHub.Instance.ReportAbusePage)
		end
	end,
	isActivated = mappedSignal,
	components = {
		Icon = function(_)
			if FFlagStandardizeSafetyIcon then
				return CommonIcon("Flag", nil, mappedSignal)
			end
			return CommonIcon("icons/menu/safety_off", "icons/menu/safety_on", mappedSignal)
		end,
	},
})