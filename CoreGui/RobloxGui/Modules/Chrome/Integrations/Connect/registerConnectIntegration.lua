local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)
local Service = require(Chrome.Service)
local ChromeUtils = require(Chrome.ChromeShared.Service.ChromeUtils)
local ConnectIcon = require(script.Parent.ConnectIcon)
local Responsive = require(CorePackages.Workspace.Packages.Responsive)
local InExperienceAppChatModal = require(CorePackages.Workspace.Packages.AppChat.InExperienceAppChatModal)
local InExperienceSideSheet = require(CorePackages.Workspace.Packages.InExperienceSideSheet)
local ChromeIntegrationUtils = require(Chrome.Integrations.ChromeIntegrationUtils)
local LocalStore = require(Chrome.ChromeShared.Service.LocalStore)

local MappedSignal = ChromeUtils.MappedSignal

local GetFStringConnectTooltipLocalStorageKey = require(Chrome.Flags.GetFStringConnectTooltipLocalStorageKey)

local MouseIconOverrideService = require(CorePackages.Workspace.Packages.CoreScriptsCommon).MouseIconOverrideService
local Symbol = require(CorePackages.Workspace.Packages.AppCommonLib).Symbol

local FocusUtils = require(CorePackages.Workspace.Packages.Chrome).FocusUtils
local UniversalAppPolicy = require(CorePackages.Workspace.Packages.UniversalAppPolicy)

local Chrome2 = require(CorePackages.Workspace.Packages.Chrome)
local SideSheetOpenBehavior = Chrome2.Enums.SideSheetOpenBehavior
local SideSheetPlacement = Chrome2.Enums.SideSheetPlacement

local defineFastFlag = game:DefineFastFlag("AppChatInExpUseUnibarNotification", false)

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local GetFFlagIsSquadEnabled = SharedFlags.GetFFlagIsSquadEnabled
local FFlagAppChatDistinctUnibarEntryPoint = SharedFlags.FFlagAppChatDistinctUnibarEntryPoint
local FFlagKeepSideSheetOpenBesideMenu = SharedFlags.FFlagKeepSideSheetOpenBesideMenu

local chatEntryPointNames = require(CorePackages.Workspace.Packages.SocialCommon).Enums.ChatEntryPointNames

local mappedSignal = MappedSignal.new(InExperienceAppChatModal.default.visibilitySignal.Event, function()
	return InExperienceAppChatModal:getVisible()
end)

return function(kind: string, initialAvailability: number)
	local fFlagIsSquadEnabled = kind == "connect_unibar" and GetFFlagIsSquadEnabled()

	local chromeUnibar = if FFlagAppChatDistinctUnibarEntryPoint and kind == "connect_unibar"
		then chatEntryPointNames.ChromeUnibar
		else nil

	local result = Service:register({
		id = kind,
		sideSheetPlacement =
			if kind == "connect_unibar" then SideSheetPlacement.Unibar else SideSheetPlacement.BelowFold,
		sideSheetOpenBehavior =
			if FFlagKeepSideSheetOpenBesideMenu then SideSheetOpenBehavior.WindowBesideSheet else nil,

		label = UniversalAppPolicy.getAppFeaturePolicies().getCanSeeChatTerminology()
			and "Feature.Chat.Title.FriendsChat"
			or "Feature.Squads.Label.Party",

		activated = function()
			local isConnectDropdown = FFlagKeepSideSheetOpenBesideMenu
				and InExperienceSideSheet.getWindowShownBesideSideSheet(false) == InExperienceSideSheet.Constants.IntegrationIds.ConnectDropdown

			if InExperienceAppChatModal:getVisible() then
				if not isConnectDropdown then
					InExperienceAppChatModal.default:setVisible(false)
				end
			else
				local function openFriendsChat() -- 1 equivalent call inferred from this helper
					local inputModeStore = Responsive.GetInputModeStore(false)
					if inputModeStore.getLastInputType(false) == Responsive.Input.Directional then
						FocusUtils.FocusOffChrome()
					end
					InExperienceAppChatModal.default:setVisible(true, chromeUnibar)
				end

				if isConnectDropdown then
					openFriendsChat() -- inferred equivalent call
				else
					ChromeIntegrationUtils.dismissRobloxMenuAndRun(openFriendsChat)
				end
			end
			LocalStore.storeForLocalPlayer(GetFStringConnectTooltipLocalStorageKey(), true)
		end,
		isActivated = mappedSignal,
		components = {
			Icon = function(props)
				return React.createElement(ConnectIcon, {
					integrationId = kind,
					isIconVisible = props.visible,
					shouldShowCustomBadge = not defineFastFlag,
					isSquadIndicatorEnabled = fFlagIsSquadEnabled,
				})
			end,
		},
		initialAvailability = initialAvailability,
	})

	if defineFastFlag then
		if fFlagIsSquadEnabled then
			local function updateNotificationBadge(p: number, flag: boolean) -- 3 equivalent calls inferred from this helper
				if p == 0 or flag then
					result.notification:clear()
				else
					result.notification:fireCount(p)
				end
			end

			InExperienceAppChatModal.default.currentSquadIdSignal.Event:Connect(function(kind)
				updateNotificationBadge(InExperienceAppChatModal.default.unreadCount, kind ~= "") -- inferred equivalent call
			end)

			InExperienceAppChatModal.default.unreadCountSignal.Event:Connect(function(p)
				updateNotificationBadge(p, InExperienceAppChatModal.default.currentSquadId ~= "") -- inferred equivalent call
			end)

			updateNotificationBadge( -- inferred equivalent call
				InExperienceAppChatModal.default.unreadCount,
				InExperienceAppChatModal.default.currentSquadId ~= ""
			)
		else
			local function updateUnreadMessageCount(p) -- 2 equivalent calls inferred from this helper
				if p == 0 then
					result.notification:clear()
				else
					result.notification:fireCount(p)
				end
			end

			InExperienceAppChatModal.default.unreadCountSignal.Event:Connect(function(p)
				updateUnreadMessageCount(p) -- inferred equivalent call
			end)

			updateUnreadMessageCount(InExperienceAppChatModal.default.unreadCount) -- inferred equivalent call
		end
	end

	local InExperienceRobloxConnect = Symbol.named("InExperienceRobloxConnect")
	InExperienceAppChatModal.default.visibilitySignal.Event:Connect(function(flag)
		if flag then
			MouseIconOverrideService.push(InExperienceRobloxConnect, Enum.OverrideMouseIconBehavior.ForceShow)
		else
			MouseIconOverrideService.pop(InExperienceRobloxConnect)
		end
	end)

	return result
end