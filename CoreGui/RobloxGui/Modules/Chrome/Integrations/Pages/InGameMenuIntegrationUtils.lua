local Chrome = script:FindFirstAncestor("Chrome")

local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local GameInviteAnalyticsManager = require(CorePackages.Workspace.Packages.GameInvite).GameInviteAnalyticsManager
local GameInviteModalManager = require(CorePackages.Workspace.Packages.GameInvite).GameInviteModalManager
local AppCommonLib = require(CorePackages.Workspace.Packages.AppCommonLib)
local Signal = AppCommonLib.Signal

local ChromeUtils = require(Chrome.ChromeShared.Service.ChromeUtils)
local MappedSignal = ChromeUtils.MappedSignal
local InExperienceSideSheet = require(CorePackages.Workspace.Packages.InExperienceSideSheet)
local FFlagKeepSideSheetOpenBesideMenu = InExperienceSideSheet.Flags.FFlagKeepSideSheetOpenBesideMenu

local InGameMenuIntegrationUtils = {}

function InGameMenuIntegrationUtils.createPageOpenSignal(key: string)
	local isName = false
	local signal = Signal.new()
	local mappedSignal = MappedSignal.new(signal, function()
		return isName
	end)

	task.defer(function()
		local SettingsHub = require(RobloxGui.Modules.Settings.SettingsHub)
		SettingsHub.CurrentPageSignal:connect(function(name)
			local entry = SettingsHub.Instance[key]
			isName = entry ~= nil and name == entry.Page.Name
			signal:fire()
		end)
	end)

	return mappedSignal
end

function InGameMenuIntegrationUtils.toggleIGMPage(key: string, enabled: boolean)
	local SettingsHub = require(RobloxGui.Modules.Settings.SettingsHub)
	local entry = SettingsHub.Instance[key]

	local v = FFlagKeepSideSheetOpenBesideMenu
		and InExperienceSideSheet.getSideSheetVisibility(false)
		and InExperienceSideSheet.getHasRoomForPeoplePage()
		and not InExperienceSideSheet.doesMenuPageCloseSideSheet(entry.Page.Name)
	if SettingsHub:GetVisibility() then
		if enabled then
			if v then
				InExperienceSideSheet.registerInGameMenuPeoplePageActions.closeMenuShownBesideSideSheet()
				return
			end
			SettingsHub:SetVisibility(false)
		elseif v then
			SettingsHub:SwitchToPage(entry, true, nil, true)
		else
			SettingsHub:SwitchToPage(entry, true)
		end
	else
		SettingsHub:SetVisibility(true, v, entry)
	end
end

function InGameMenuIntegrationUtils.toggleInviteFriendsPage()
	if GameInviteModalManager:isGameModalOpen() then
		GameInviteModalManager:closeModal()
		return
	end

	local SettingsHub = require(RobloxGui.Modules.Settings.SettingsHub)
	GameInviteAnalyticsManager:withButtonName(GameInviteAnalyticsManager.ButtonName.SettingsHub)
	SettingsHub:InviteToGame()
end

return InGameMenuIntegrationUtils