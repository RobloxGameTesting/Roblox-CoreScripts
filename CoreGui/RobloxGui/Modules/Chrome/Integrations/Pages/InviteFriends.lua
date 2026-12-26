local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Chrome2 = require(CorePackages.Workspace.Packages.Chrome)
local GameInviteModalManager = require(CorePackages.Workspace.Packages.GameInvite).GameInviteModalManager

local FFlagGameInviteInExpJoinOrInviteLabel = require(CorePackages.Workspace.Packages.GameInvite.FFlagGameInviteInExpJoinOrInviteLabel)
local isPlatformInviteUIEnabled = require(CorePackages.Workspace.Packages.GameInvite.isPlatformInviteUIEnabled)
local AppCommonLib = require(CorePackages.Workspace.Packages.AppCommonLib)

local Service = require(Chrome.Service)
local CommonIcon = require(Chrome.Integrations.CommonIcon)
local ChromeUtils = require(Chrome.ChromeShared.Service.ChromeUtils)
local MappedSignal = ChromeUtils.MappedSignal
local SideSheetOpenBehavior = Chrome2.Enums.SideSheetOpenBehavior
local SideSheetPlacement = Chrome2.Enums.SideSheetPlacement

local FFlagKeepSideSheetOpenBesideMenu = require(CorePackages.Workspace.Packages.SharedFlags).FFlagKeepSideSheetOpenBesideMenu
local Signal = AppCommonLib.Signal

local InGameMenuIntegrationUtils = require(script.Parent.InGameMenuIntegrationUtils)

local InExperienceSideSheet = require(CorePackages.Workspace.Packages.InExperienceSideSheet)
local IntegrationIds = InExperienceSideSheet.Constants.IntegrationIds

local signal = Signal.new()
local mappedSignal = MappedSignal.new(signal, function()
	return GameInviteModalManager:isGameModalOpen()
end)
GameInviteModalManager.ToggleGameInviteModalEvent.Event:Connect(function()
	signal:fire()
end)

local function shouldShowInviteFriends(): boolean -- 1 equivalent call inferred from this helper
	return not RunService:IsStudio() and Players.LocalPlayer ~= nil and Players.LocalPlayer.UserId > 0
end

return Service:register({
	initialAvailability = if shouldShowInviteFriends() -- inferred equivalent call
		then Service.AvailabilitySignal.Available
		else Service.AvailabilitySignal.Unavailable,
	id = IntegrationIds.InviteFriends,
	label = FFlagGameInviteInExpJoinOrInviteLabel
		and not isPlatformInviteUIEnabled()
		and "CoreScripts.InGameMenu.PageTitle.JoinOrInvite"
		or "CoreScripts.InGameMenu.PageTitle.InviteFriends",

	sideSheetPlacement = SideSheetPlacement.AboveFold,
	sideSheetOpenBehavior = if FFlagKeepSideSheetOpenBesideMenu then SideSheetOpenBehavior.WindowBesideSheet else nil,
	activated = InGameMenuIntegrationUtils.toggleInviteFriendsPage,
	isActivated = mappedSignal,
	components = {
		Icon = function()
			return CommonIcon("PersonArrowFromBottomRight", nil, mappedSignal)
		end,
	},
})