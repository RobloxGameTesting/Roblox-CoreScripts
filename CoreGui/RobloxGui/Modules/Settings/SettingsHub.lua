local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local FFlagEnableNewBackpack = require(CorePackages.Workspace.Packages.SharedFlags).FFlagEnableNewBackpack
local features = if FFlagEnableNewBackpack then require(CorePackages.Workspace.Packages.System).Features else nil
local Symbol = require(CorePackages.Workspace.Packages.AppCommonLib).Symbol
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local IXPService = game:GetService("IXPService")
local TelemetryService = game:GetService("TelemetryService")

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local FFlagResponsiveUnitsDeprecateTenFoot = require(CorePackages.Workspace.Packages.SharedFlags).FFlagResponsiveUnitsDeprecateTenFoot
local isEnabled = require(RobloxGui.Modules.TenFootInterface):IsEnabled()
local v = isEnabled and not FFlagResponsiveUnitsDeprecateTenFoot

local Roact = require(CorePackages.Packages.Roact)
local Cryo = require(CorePackages.Packages.Cryo)
local Otter = require(CorePackages.Packages.Otter)
local React = require(CorePackages.Packages.React)
local ReactRoblox = require(CorePackages.Packages.ReactRoblox)

local Foundation = require(CorePackages.Packages.Foundation)
local FoundationProvider = Foundation.FoundationProvider

local CoreScriptsRoactCommon = require(CorePackages.Workspace.Packages.CoreScriptsRoactCommon)
local Traversal = CoreScriptsRoactCommon.Traversal

local InExperienceMenuReact = require(script.Parent.InExperienceMenuReact)
local InExperienceMenuReactPage = require(script.Parent.Pages.InExperienceMenuReactPage)
local ReactPageSignal = require(script.Parent.ReactPageSignal)
local isAppChatShownBesideSideSheet = require(script.Parent.isAppChatShownBesideSideSheet)
local sideSheetSystemScrimPolicy = require(script.Parent.sideSheetSystemScrimPolicy)
local Utils = require(script.Parent.Integrations.Utils)
local Utility = require(RobloxGui.Modules.Settings.Utility)
local VRHub = require(CorePackages.Workspace.Packages.VrCommon).VRHub
local CachedPolicyService = require(CorePackages.Workspace.Packages.CachedPolicyService)
local PerfUtils = require(RobloxGui.Modules.Common.PerfUtils)
local CoreScriptsCommon = require(CorePackages.Workspace.Packages.CoreScriptsCommon)
local MouseIconOverrideService = CoreScriptsCommon.MouseIconOverrideService
local InGameMenu = CoreScriptsCommon.Constants.InGameMenu
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local isSubjectToDesktopPolicies = SharedFlags.isSubjectToDesktopPolicies
local TabHeader = require(RobloxGui.Modules.Settings.Components.TabHeader)
local SwitchTabHint = TabHeader.SwitchTabHint
local MenuBackButton = require(RobloxGui.Modules.Settings.Components.MenuBackButton)
local MenuFrontButton = require(RobloxGui.Modules.Settings.Components.MenuFrontButton)
local MenuButtonsContainer = require(RobloxGui.Modules.Settings.Components.MenuButtons.MenuButtonsContainer)
local RoactAppExperiment = require(CorePackages.Packages.RoactAppExperiment)
local IXPServiceWrapper = require(CorePackages.Workspace.Packages.IxpServiceWrapper).IXPServiceWrapper
local AppFonts = require(CorePackages.Workspace.Packages.Style).AppFonts
local CapturesPolicy = require(CorePackages.Workspace.Packages.CapturesInExperience).CapturesPolicy
local InExperienceCapabilities = require(CorePackages.Workspace.Packages.InExperienceCapabilities).InExperienceCapabilities
local getCamMicPermissions = require(CoreGui.RobloxGui.Modules.Settings.getCamMicPermissions)
local Create = require(CorePackages.Workspace.Packages.AppCommonLib).Create
local Stores = require(CorePackages.Workspace.Packages.CoreGuiCommon).Stores
local Signals = require(CorePackages.Packages.Signals)
local createSignal = Signals.createSignal
local appStyleProvider = require(CorePackages.Packages.UIBlox).App.Style.AppStyleProvider
local dark = require(CorePackages.Packages.Foundation).Enums.ColorMode.Dark
local isSpatial = require(CorePackages.Workspace.Packages.AppCommonLib).isSpatial
local HelpPage = require(CorePackages.Workspace.Packages.HelpPage)
local leaveGame = require(RobloxGui.Modules.Settings.leaveGame)

local Theme = require(script.Parent.Theme)

local backgroundColor = Theme.color("SETTINGS_SHIELD", Color3.new(41 / 255, 41 / 255, 41 / 255))
local backgroundTransparency = Theme.transparency("SETTINGS_SHIELD_TRANSPARENCY", 0.2)

local SHIELD_INACTIVE_POSITION = Theme.SHIELD_INACTIVE_POSITION

local SettingsHubCursorOverride = Symbol.named("SettingsHubCursorOverride")

local yOffset = if v then 32 elseif Utility:IsSmallTouchScreen() then 24 else 26

local duration = game:DefineFastInt("CheckLeaveGameUpsellCooldown", 300)
local defineFastInt = game:DefineFastInt("GetServerChannelRetries", 10)

local SharedFlags2 = require(CorePackages.Workspace.Packages.SharedFlags)
local Flags = require(script.Parent.Flags)

local v2 = {
	EngineFeatureRbxAnalyticsServiceExposePlaySessionId = game:GetEngineFeature("RbxAnalyticsServiceExposePlaySessionId"),
	EngineFeatureTeleportHistoryButtons = game:GetEngineFeature("TeleportHistoryButtons"),
	EngineFeaturePlayerScriptStatusProperty = game:GetEngineFeature("PlayerScriptStatusProperty"),
	FFlagPreventHiddenSwitchPage = game:DefineFastFlag("PreventHiddenSwitchPage", false),
	FFlagFixDisableTopPaddingError = game:DefineFastFlag("FixDisableTopPaddingError", false),
	FFlagWaitPlayerModuleStatus = game:DefineFastFlag("WaitPlayerModuleStatus", false),

	FFlagEnableInGameMenuDurationLogger = require(RobloxGui.Modules.Common.Flags.GetFFlagEnableInGameMenuDurationLogger)(),
	isNewInGameMenuEnabled = require(RobloxGui.Modules.isNewInGameMenuEnabled),

	GetFFlagRemoveAssetVersionEndpoint = require(RobloxGui.Modules.Flags.GetFFlagRemoveAssetVersionEndpoint),
	GetFFlagNewEventIngestPlayerScriptsDimensions = require(RobloxGui.Modules.Flags.GetFFlagNewEventIngestPlayerScriptsDimensions),

	GetFFlagReportAbuseMenuEntrypointAnalytics = require(RobloxGui.Modules.Settings.Flags.GetFFlagReportAbuseMenuEntrypointAnalytics),
	GetFFlagEnableLeaveGameUpsellEntrypoint = require(RobloxGui.Modules.Settings.Flags.GetFFlagEnableLeaveGameUpsellEntrypoint),
	GetFStringInExperienceMenuIXPLayer = require(RobloxGui.Modules.Settings.Flags.GetFStringInExperienceMenuIXPLayer),
	GetFStringExitModalIXPLayer = require(RobloxGui.Modules.Settings.Flags.GetFStringExitModalIXPLayer),
	GetFStringInExperienceMenuIXPVar = require(RobloxGui.Modules.Settings.Flags.GetFStringInExperienceMenuIXPVar),
	FFlagSpatialUIFixMenuPanelChatExclusive = require(RobloxGui.Modules.Settings.Flags.FFlagSpatialUIFixMenuPanelChatExclusive),
	FFlagAppChatLeaveMenuHandoffToSideSheet = require(RobloxGui.Modules.Settings.Flags.FFlagAppChatLeaveMenuHandoffToSideSheet),
	FFlagRemoveLoadingTimeout = require(RobloxGui.Modules.Flags.FFlagRemoveLoadingTimeout),
	FFlagVRFlatPresentationCoreScripts = require(RobloxGui.Modules.Flags.FFlagVRFlatPresentationCoreScripts),

	ChromeEnabled = require(CorePackages.Workspace.Packages.Chrome).Enabled(),
	FFlagRespawnChromeShortcutTelemetry = require(RobloxGui.Modules.Chrome.Flags.FFlagRespawnChromeShortcutTelemetry),

	FFlagLocalizeVersionLabels = settings():GetFFlag("LocalizeVersionLabels"),

	isInExperienceUIVREnabled = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).isInExperienceUIVREnabled,
	InExperienceUIVRIXP = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).InExperienceUIVRIXP,
	FFlagAddSwitchTabHintsToIEM = SharedFlags2.FFlagAddSwitchTabHintsToIEM,
	GetFFlagEnableAppChatInExperience = SharedFlags2.GetFFlagEnableAppChatInExperience,
	GetFFlagEnableInExpPhoneVoiceUpsellEntrypoints = SharedFlags2.GetFFlagEnableInExpPhoneVoiceUpsellEntrypoints,
	GetFFlagDisplayServerChannel = SharedFlags2.GetFFlagDisplayServerChannel,
	FFlagSettingsHubIndependentBackgroundVisibility = SharedFlags2.getFFlagSettingsHubIndependentBackgroundVisibility(),
	GetFFlagPackagifySettingsShowSignal = SharedFlags2.GetFFlagPackagifySettingsShowSignal,
	FFlagEnableConsoleExpControls = SharedFlags2.FFlagEnableConsoleExpControls,
	FFlagIEMTabFocusNav = SharedFlags2.FFlagIEMTabFocusNav,
	FFlagIEMFocusNavSupportNewButtons = Flags.FFlagIEMFocusNavSupportNewButtons,
	FFlagAddUILessMode = SharedFlags2.FFlagAddUILessMode,
	FIntAddUILessModeVariant = SharedFlags2.FIntAddUILessModeVariant,
	FFlagInExperienceReportClosingBugfix = SharedFlags2.FFlagInExperienceReportClosingBugfix,
	FFlagEnableSettingsHubUIDelegateRollout = SharedFlags2.FFlagEnableSettingsHubUIDelegateRollout,
	FFlagAddIEMProfilePage = SharedFlags2.FFlagAddIEMProfilePage,
	FFlagFixSpatialUICaptures = SharedFlags2.FFlagFixSpatialUICaptures,
	FFlagUseUIOverlayForCloudPlay = SharedFlags2.FFlagUseUIOverlayForCloudPlay,
	FFlagVoiceRewarmTelemetry = SharedFlags2.FFlagVoiceRewarmTelemetry,

	FFlagAddTraversalBackButton = Traversal.Flags.FFlagAddTraversalBackButton,
	FFlagAddTraversalHistory = Traversal.Flags.FFlagAddTraversalHistory,
	FFlagEnableSystemScrimInSettingsHub = game:DefineFastFlag("EnableSystemScrimInSettingsHub", false),
	FFlagSideSheetScrimCoversSafeZone = game:DefineFastFlag("SideSheetScrimCoversSafeZone", false),

	FFlagHelpPageIXPExposure = HelpPage.Flags.FFlagHelpPageIXPExposure,
	FStringHelpPageIXPLayer = HelpPage.Flags.FStringHelpPageIXPLayer,

	FFlagFixDisabledScrollOnIos = game:DefineFastFlag("FixDisabledScrollOnIos", false),

	FFlagAddInviteFriendsIntegration = SharedFlags2.FFlagAddInviteFriendsIntegration,
	FFlagIntegrateTraversalHistoryInSideSheet = SharedFlags2.FFlagIntegrateTraversalHistoryInSideSheet,
	FFlagMoveTraversalButtonToSideSheet = SharedFlags2.FFlagMoveTraversalButtonToSideSheet,
	FFlagShowSwitchServerButton = SharedFlags2.FFlagShowSwitchServerButton,
	isExitModalRemoved = require(RobloxGui.Modules.Settings.Flags.isExitModalRemoved),
	FFlagEnableExitModalExposure = game:DefineFastFlag("EnableExitModalExposure", false),
	FFlagRemoveLeaveGameToHomePage = game:DefineFastFlag("RemoveLeaveGameToHomePage", false),
}

local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")
local ContentProvider = game:GetService("ContentProvider")
local StarterGui = game:GetService("StarterGui")
local StarterPlayer = game:GetService("StarterPlayer")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local VRService = game:GetService("VRService")
local HttpRbxApiService = game:GetService("HttpRbxApiService")
local HttpService = game:GetService("HttpService")
local userSettings = UserSettings()
local gameSettings = userSettings.GameSettings
local ExperienceMenuSessionManagerInstance = require(CorePackages.Workspace.Packages.InExperienceSessionization).ExperienceMenuSessionManagerInstance

local PlatformService
pcall(function() PlatformService = game:GetService("PlatformService") end)

local PlatformFriendsService
pcall(function() PlatformFriendsService = game:GetService("PlatformFriendsService") end)

local GetServerVersion
spawn(function()
	GetServerVersion = RobloxReplicatedStorage:WaitForChild("GetServerVersion", math.huge)
end)

local GetServerChannel
if v2.GetFFlagDisplayServerChannel() then
	spawn(function()
		GetServerChannel = RobloxReplicatedStorage:WaitForChild("GetServerChannel", math.huge)
	end)
end

RobloxGui:WaitForChild("Modules"):WaitForChild("TenFootInterface")

local BaseUrl = ContentProvider.BaseUrl
local visible = not string.find(BaseUrl, "www.roblox.com")
local DevConsoleMaster = require(RobloxGui.Modules.DevConsoleMaster)

local lastInputTypeChangedConnection
local flag = false

local serverVersionBlocking
local serverChannelBlocking

local SettingsFullScreenTitleBar = require(RobloxGui.Modules.Settings.Components.SettingsFullScreenTitleBar)

local MenuLeaveGameTelemetryConfig = require(RobloxGui.Modules.Settings.Analytics.MenuLeaveGameTelemetryConfig)
local MenuResetCharacterTelemetryConfig = require(RobloxGui.Modules.Settings.Analytics.MenuResetCharacterTelemetryConfig)
local MenuResumeTelemetryConfig = require(RobloxGui.Modules.Settings.Analytics.MenuResumeTelemetryConfig)

local ReactPageAnalytics = require(RobloxGui.Modules.Settings.Analytics.ReactPageAnalytics)

local GameInvite = require(CorePackages.Workspace.Packages.GameInvite)
local GameInviteModalManager = GameInvite.GameInviteModalManager
local GameInviteConstants = GameInvite.GameInviteConstants

local CapturesApp = require(RobloxGui.Modules.Captures.CapturesApp)
local getCloudClientService = require(CorePackages.Workspace.Packages.InExperienceCloudPlay).getCloudClientService

local Constants = require(
	RobloxGui.Modules:WaitForChild("InGameMenu"):WaitForChild("Resources"):WaitForChild("Constants")
)

local isSubjectToChinaPolicies = CachedPolicyService:IsSubjectToChinaPolicies()

local default = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default
local VoiceChatConstants = require(RobloxGui.Modules.VoiceChat.Constants)
local defineFastFlag = game:DefineFastFlag("SettingsHubRaceConditionFix", false)
local defineFastFlag2 = game:DefineFastFlag("FixReportButtonCutOff", false)

local InExperienceAppChatModal = require(CorePackages.Workspace.Packages.AppChat.InExperienceAppChatModal)

local settingsShowSignal = if v2.GetFFlagPackagifySettingsShowSignal()
	then require(CorePackages.Workspace.Packages.CoreScriptsCommon).SettingsShowSignal
	else nil
local settingsUtility = if v2.GetFFlagPackagifySettingsShowSignal()
	then require(CorePackages.Workspace.Packages.CoreScriptsCommon).SettingsUtility
	else nil

local options = {
	frequency = 4,
	dampingRatio = 1,
}

local InExperienceSideSheet = require(CorePackages.Workspace.Packages.InExperienceSideSheet)
local getDidSideSheetOpenWithPeoplePage = InExperienceSideSheet.getDidSideSheetOpenWithPeoplePage
local getHasRoomForPeoplePage = InExperienceSideSheet.getHasRoomForPeoplePage
local getIsPeoplePageOpen = InExperienceSideSheet.getIsPeoplePageOpen
local getSideSheetAnimationDuration = InExperienceSideSheet.getSideSheetAnimationDuration
local getSideSheetDrawerWidth = InExperienceSideSheet.getSideSheetDrawerWidth
local getBesideSideSheetWindowArea = InExperienceSideSheet.getBesideSideSheetWindowArea
local getSideSheetMenuPageHeight = InExperienceSideSheet.getSideSheetMenuPageHeight
local getSideSheetMenuPageWidth = InExperienceSideSheet.getSideSheetMenuPageWidth
local toggleSideSheet = InExperienceSideSheet.toggleSideSheet
local logSidesheetClosed = InExperienceSideSheet.logSidesheetClosed
local shouldDismissPairedSideSheetAfterInvite = InExperienceSideSheet.shouldDismissPairedSideSheetAfterInvite
local Source = InExperienceSideSheet.Analytics.Source
local IntegrationIds = InExperienceSideSheet.Constants.IntegrationIds
local NominalSideSheetWidth = InExperienceSideSheet.Constants.NominalSideSheetWidth
local flag2 = InExperienceSideSheet.Flags.FIntSideSheetLoadBehavior ~= InExperienceSideSheet.Constants.SideSheetLoadBehavior.Startup
local getSideSheetVisibility = InExperienceSideSheet.getSideSheetVisibility
local setupInGameMenuPeoplePageActions = InExperienceSideSheet.setupInGameMenuPeoplePageActions
local setupMenuBesideSideSheet = InExperienceSideSheet.setupMenuBesideSideSheet
local setupPeoplePageOpenTracking = InExperienceSideSheet.setupPeoplePageOpenTracking
local doesMenuPageCloseSideSheet = InExperienceSideSheet.doesMenuPageCloseSideSheet
local doesMenuStayOpenAloneOnSideSheetRelease = InExperienceSideSheet.doesMenuStayOpenAloneOnSideSheetRelease
local getIsMenuShownBesideSideSheet = InExperienceSideSheet.getIsMenuShownBesideSideSheet
local setIsMenuShownBesideSideSheet = InExperienceSideSheet.setIsMenuShownBesideSideSheet
local getWindowShownBesideSideSheet = InExperienceSideSheet.getWindowShownBesideSideSheet
local setDidSideSheetOpenWithPeoplePage = InExperienceSideSheet.setDidSideSheetOpenWithPeoplePage
local setWindowShownBesideSideSheet = InExperienceSideSheet.setWindowShownBesideSideSheet
local closePeoplePageWhenNoRoomBesideSideSheet = InExperienceSideSheet.closePeoplePageWhenNoRoomBesideSideSheet
local FFlagKeepSideSheetOpenBesideMenu = InExperienceSideSheet.Flags.FFlagKeepSideSheetOpenBesideMenu
local FFlagSideSheetOpenPeoplePage = InExperienceSideSheet.Flags.FFlagSideSheetOpenPeoplePage

local FFlagClosePeoplePageWhenNoRoomBesideSideSheet = InExperienceSideSheet.Flags.FFlagClosePeoplePageWhenNoRoomBesideSideSheet
local isSideSheetEnabled = require(CorePackages.Workspace.Packages.InExperienceSideSheetUtils.isSideSheetEnabled)
local GetSwitchServerStore = require(CorePackages.Workspace.Packages.SwitchServer).GetSwitchServerStore
local isPioneerLaunch = require(CorePackages.Workspace.Packages.PioneerUtils).isPioneerLaunch

require(RobloxGui.Modules.Settings.ReactPageFactory)

local fFlagLocalizeVersionLabels = v2.FFlagLocalizeVersionLabels or isSubjectToChinaPolicies
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local function tryTranslate(p, p2) -- 12 equivalent calls inferred from this helper
	if not RobloxTranslator then
		return p2
	end
	local success, result = pcall(RobloxTranslator.FormatByKey, RobloxTranslator, p)
	if success then return result end
	return p2
end

local ChatSelector = require(RobloxGui.Modules.ChatSelector)
local guiInset = GuiService:GetGuiInset()
local udim = UDim2.new(0, 0, 0, -guiInset.Y)
local udim_2 = UDim2.new(1, 0, 1, guiInset.Y)

local function GetServerVersionBlocking() -- 1 equivalent call inferred from this helper
	if serverVersionBlocking then
		return serverVersionBlocking
	end
	if not GetServerVersion then
		repeat
			wait()
		until GetServerVersion
	end
	serverVersionBlocking = GetServerVersion:InvokeServer()
	return serverVersionBlocking
end

local function GetServerChannelBlocking()
	if serverChannelBlocking then
		return serverChannelBlocking
	end

	local currentDefineFastInt = defineFastInt
	if not GetServerChannel then
		repeat
			task.wait()
			currentDefineFastInt -= 1
		until GetServerChannel or currentDefineFastInt == 0
	end
	if GetServerChannel then
		serverChannelBlocking = GetServerChannel:InvokeServer()
	else
		warn("GetServerChannelRemote not available")
		serverChannelBlocking = "Unknown"
	end
	return serverChannelBlocking
end

local function GetPlaceVersionText() -- 1 equivalent call inferred from this helper
	if v2.GetFFlagRemoveAssetVersionEndpoint() then
		return game.PlaceVersion
	end

	local placeVersion = game.PlaceVersion

	pcall(function()
		local async = HttpRbxApiService:GetAsync(string.format("assets/%d/versions", game.PlaceId))
		local decoded = HttpService:JSONDecode(async)
		local versionNumber = decoded[1].VersionNumber
		placeVersion = string.format("%s (Latest: %d)", placeVersion, versionNumber)
	end)

	return placeVersion
end

local function createReactPage(parent)
	return Create("Frame")(
		{
			Name = "InExperienceMenuPage",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0, 0),
			Visible = false,
			Parent = parent,
		}
	)
end
local function CreateSettingsHub()
	local hub = {}
	hub.Visible = false
	hub.Active = true
	hub.Pages = { CurrentPage = nil, PageTable = {} }
	hub.MenuStack = {}
	hub.TabHeaders = {}
	hub.BottomBarButtonsComponents = {}
	hub.ResizedConnection = nil
	hub.BackBarVisibleConnection = nil
	if v2.EngineFeatureTeleportHistoryButtons then
		hub.FrontBarVisibleConnection = nil
	end
	hub.PreferredTransparencyChangedConnection = nil
	hub.TabConnection = nil

	hub.LeaveGamePage = require(RobloxGui.Modules.Settings.Pages.LeaveGame)
	if v2.GetFFlagEnableLeaveGameUpsellEntrypoint() then
		hub.LeaveGameUpsellPage = require(RobloxGui.Modules.Settings.Pages.LeaveGameUpsell.LeaveGameUpsell)
	else
		hub.LeaveGameUpsellPage = nil
	end
	hub.ResetCharacterPage = require(RobloxGui.Modules.Settings.Pages.ResetCharacter)

	if v2.GetFFlagPackagifySettingsShowSignal() then
		hub.SettingsShowSignal = settingsShowSignal
	else
		hub.SettingsShowSignal = Utility:CreateSignal()
	end
	if v2.GetFFlagPackagifySettingsShowSignal() then
		hub.CurrentPageSignal = settingsUtility.CreateSignal()
	else
		hub.CurrentPageSignal = Utility:CreateSignal()
	end
	hub.OpenStateChangedCount = 0
	hub.BottomButtonFrame = nil
	hub.addMenuKeyBindings = nil
	hub.removeMenuKeyBindings = nil
	if v2.FFlagIEMFocusNavSupportNewButtons then
		hub.ResumeMenuButton = nil
	end
	hub.hasMicPermissions = false
	if v2.GetFFlagEnableLeaveGameUpsellEntrypoint() then
		hub.checkedUpsell = false
		hub.leaveGameUpsellProp = VoiceChatConstants.PHONE_UPSELL_VALUE_PROP.None
		hub.sessionStartTime = os.time()
	end
	hub.isFetchingMicPermissions = true
	if v2.FFlagAddUILessMode and v2.FIntAddUILessModeVariant ~= 0 then
		hub.uiLessStore = Stores.GetUILessStore(false)
	end
	hub.PageTitleLabel = nil
	hub.PageTitleCloseButton = nil
	hub.PageTitleHeader = nil

	hub.isMuted = nil
	hub.lastVoiceRecordingIndicatorTextUpdated = nil

	hub.playSessionId = ""
	if v2.EngineFeatureRbxAnalyticsServiceExposePlaySessionId then
		hub.playSessionId = RbxAnalyticsService:GetPlaySessionId()
	end

	hub.reactPageAnalytics = ReactPageAnalytics.new()

	local changedConnection
	local canvasPositionChangedConnection

	local poppedMenu = Instance.new("BindableEvent")
	poppedMenu.Name = "PoppedMenu"
	hub.PoppedMenu = poppedMenu.Event

	hub.ReactPage = nil
	hub.ReactPage = createReactPage()

	local function getCurrentPageName() -- 5 equivalent calls inferred from this helper
		local currentPage = hub.Pages.CurrentPage
		return if currentPage then currentPage.Page.Name else nil
	end

	local function shouldShowHubBar(currentPage): boolean -- 4 equivalent calls inferred from this helper
		currentPage = currentPage or hub.Pages.CurrentPage
		if isSideSheetEnabled then
			return currentPage.ShouldShowHubBar == true
		end
		return currentPage.ShouldShowBottomBar == true
	end

	local function updatePageTitleHeader(currentPage) -- 2 equivalent calls inferred from this helper
		if not shouldShowHubBar(currentPage) or not currentPage.TabHeader then -- inferred equivalent call
			hub.PageTitleLabel.Text = ""
			return
		end

		hub.PageTitleLabel.Text = currentPage.TabHeader.TabLabel.Title.Text
	end

	local function setTabHeaderSelection(object) -- 3 equivalent calls inferred from this helper
		if not v2.FFlagIEMTabFocusNav then
			return
		end
		local tabHeader = object:GetTabHeader()
		if not tabHeader then
			return
		end
		for _, nextSelectionDown in object.FirstSelectableObjects do
			nextSelectionDown.NextSelectionUp = tabHeader
			tabHeader.NextSelectionDown = nextSelectionDown
		end
	end

	local function updateTabHeaderWrapping() -- 2 equivalent calls inferred from this helper
		if not v2.FFlagIEMTabFocusNav then return end
		for _, tabHeader in hub.TabHeaders do
			tabHeader.NextSelectionLeft = nil
			tabHeader.NextSelectionRight = nil
		end
		local len = #hub.TabHeaders
		if len < 2 then return end
		hub.TabHeaders[1].NextSelectionLeft = hub.TabHeaders[len]
		hub.TabHeaders[len].NextSelectionRight = hub.TabHeaders[1]
	end

	local function setBottomBarSelection(object)
		if not hub.BottomButtonFrame and not object then
			return
		end

		if v2.FFlagIEMFocusNavSupportNewButtons and hub.ResumeMenuButton then
			object.PageNextSelectionDown = hub.ResumeMenuButton
		end

		if v2.FFlagIEMTabFocusNav and hub.BottomButtonFrame then
			local tabHeader = object:GetTabHeader()

			local resumeMenuButton = hub.ResumeMenuButton
			if resumeMenuButton then
				for k, _ in pairs(hub.Pages.PageTable) do
					local tabHeader2 = k:GetTabHeader()
					if tabHeader2 then
						tabHeader2.NextSelectionUp = resumeMenuButton
					end
				end
			end
			for _, guiObject in hub.BottomButtonFrame:GetDescendants() do
				if guiObject:IsA("GuiObject") and guiObject.Selectable then
					guiObject.NextSelectionDown = tabHeader
				end
			end
		end

		for _, nextSelectionUp in object.LastSelectableObjects do
			hub.BottomButtonFrame.SelectionBehaviorUp = Enum.SelectionBehavior.Escape
			hub.BottomButtonFrame.NextSelectionUp = nextSelectionUp
			nextSelectionUp.NextSelectionDown = object.PageNextSelectionDown
			if v2.FFlagIEMFocusNavSupportNewButtons then
				for _, guiObject in hub.BottomButtonFrame:GetDescendants() do
					if guiObject:IsA("GuiObject") and guiObject.Selectable then
						guiObject.NextSelectionUp = nextSelectionUp
					end
				end
			end
		end
		if #object.LastSelectableObjects < 1 then
			hub.BottomButtonFrame.SelectionBehaviorUp = Enum.SelectionBehavior.Stop
			hub.BottomButtonFrame.NextSelectionUp = nil
			if v2.FFlagIEMFocusNavSupportNewButtons then
				for _, guiObject in hub.BottomButtonFrame:GetDescendants() do
					if guiObject:IsA("GuiObject") and guiObject.Selectable then
						guiObject.NextSelectionUp = if v2.FFlagIEMTabFocusNav then object:GetTabHeader() else nil
					end
				end
			end
		end
	end

	local function shouldShowBottomBar(currentPage): boolean -- 6 equivalent calls inferred from this helper
		currentPage = currentPage or hub.Pages.CurrentPage

		if (Utility:IsPortrait() or Utility:IsSmallTouchScreen()) and not Theme.AlwaysShowBottomBar() then
			return false
		end

		return currentPage ~= nil and currentPage.ShouldShowBottomBar == true
	end

	local function shouldDisableDefaultScroll(p): boolean -- 2 equivalent calls inferred from this helper
		p = p or hub.Pages.CurrentPage
		return p ~= nil and p.ShouldDisableDefaultScroll == true
	end

	local function setBottomBarBindings() -- 5 equivalent calls inferred from this helper
		if not hub.Visible then
			return
		end

		if hub.addMenuKeyBindings then
			hub.addMenuKeyBindings()
		end

		if hub.BottomButtonFrame then
			hub.BottomButtonFrame.Visible = true
		end
	end

	local function removeBottomBarBindings(seconds) -- 1 equivalent call inferred from this helper
		if hub.removeMenuKeyBindings then
			hub.removeMenuKeyBindings()
		end

		local openStateChangedCount = hub.OpenStateChangedCount
		local function fn() -- 1 equivalent call inferred from this helper
			if hub.OpenStateChangedCount == openStateChangedCount and hub.BottomButtonFrame then
				hub.BottomButtonFrame.Visible = false
			end
		end

		if seconds then
			delay(seconds, fn)
		else
			fn() -- inferred equivalent call
		end
	end

	local function hideVoiceUx() -- 1 equivalent call inferred from this helper
		local muteButtonButton = hub.MuteButtonButton
		if muteButtonButton then
			muteButtonButton.Visible = false
			muteButtonButton:Destroy()
		end
	end

	local flag3 = false
	local eventConnection

	local function setupVoiceListeners()
		if game:GetEngineFeature("VoiceChatSupported") and not flag3 then
			flag3 = true
			local function showUI()
				hub.VoiceRecordingText.Visible = true
				local service = default:getService()
				service.StateChanged:Connect(function(_, newState)
					if newState == Enum.VoiceChatState.Joined then
						hub.VoiceRecordingText.Visible = true
					end
				end)
				default:SetupParticipantListeners()
				local function fn(p)
					hub.hasMicPermissions = p.hasMicPermissions
				end
				getCamMicPermissions(fn, nil, true, "PermissionsButtons.getPermissions")
				eventConnection = default.muteChanged.Event:Connect(function(isMuted)
					hub.isMuted = isMuted
					hub.lastVoiceRecordingIndicatorTextUpdated = tick()
					hub.voiceRecordingIndicatorTextMotor:setGoal(Otter.instant(0))
					if hub.isMuted then
						hub.VoiceRecordingText.Text = tryTranslate("InGame.CommonUI.Label.MicOff", "Mic Off") -- inferred equivalent call
					else
						hub.VoiceRecordingText.Text = tryTranslate( -- inferred equivalent call
							"InGame.CommonUI.Label.MicOnRecording",
							"Mic On (recording audio)"
						)
					end
				end)
			end
			local function hideUI()
				hub.VoiceRecordingText.Visible = false
				hideVoiceUx() -- inferred equivalent call
				if eventConnection then
					eventConnection:Disconnect()
				end
			end

			if default.voiceUIVisible then
				showUI()
			end
			default.showVoiceUI.Event:Connect(showUI)
			default.hideVoiceUI.Event:Connect(hideUI)
		end
	end

	if not defineFastFlag then
		setupVoiceListeners()
	end

	function hub:GetRespawnBehaviour()
		return
			hub:GetExperienceControlStore().getCanRespawn(false),
			hub:GetExperienceControlStore().getCustomRespawnCallback(false)
	end

	hub.RespawnBehaviourChangedEvent = Instance.new("BindableEvent")

	StarterGui:RegisterSetCore("ResetButtonCallback", function(value)
		local isBindableEvent = typeof(value) == "Instance" and value:IsA("BindableEvent")
		if isBindableEvent or type(value) == "boolean" then
			hub.ResetCharacterPage:SetResetCallback(value)
		else
			warn("ResetButtonCallback must be set to a BindableEvent or a boolean")
		end
		local canRespawn = hub:GetExperienceControlStore().getCanRespawn(false)
		if value == false then
			hub:GetExperienceControlStore().setCanRespawn(false)
			if isSideSheetEnabled then
				InExperienceSideSheet.setIsRespawnEnabled(false)
			end
		elseif not canRespawn and (isBindableEvent or value == true) then
			hub:GetExperienceControlStore().setCanRespawn(true)
			if isSideSheetEnabled then
				InExperienceSideSheet.setIsRespawnEnabled(true)
			end
		end
		if isBindableEvent then
			hub:GetExperienceControlStore().setCustomRespawnCallback(value)
		end
		hub.RespawnBehaviourChangedEvent:Fire(
			hub:GetExperienceControlStore().getCanRespawn(false),
			hub:GetExperienceControlStore().getCustomRespawnCallback(false)
		)
	end)

	StarterGui:RegisterGetCore("ResetButtonCallback", function()
		local respawnBehaviour = hub:GetRespawnBehaviour()
		return respawnBehaviour
	end)

	local setVisibilityInternal

	local signal, setCanRespawn = createSignal(true)
	local signal2, setCustomRespawnCallback = createSignal(nil)

	function hub:GetExperienceControlStore()
		return {
			getCanRespawn = signal,
			getCustomRespawnCallback = signal2,
			setCanRespawn = setCanRespawn,
			setCustomRespawnCallback = setCustomRespawnCallback,
			onLeaveGame = function(source: string)
				if not hub:GetVisibility() then
					return
				end

				hub:AddToMenuStack(hub.Pages.CurrentPage)
				hub.HubBar.Visible = false
				if
					v2.GetFFlagEnableLeaveGameUpsellEntrypoint()
					and hub.leaveGameUpsellProp ~= VoiceChatConstants.PHONE_UPSELL_VALUE_PROP.None
				then
					hub:SwitchToPage(hub.LeaveGameUpsellPage, false)
				else
					hub:SwitchToPage(hub.LeaveGamePage, false, nil, true)
				end

				TelemetryService:LogCounter(MenuLeaveGameTelemetryConfig, {
					customFields = { source = source },
				})
			end,
			onRespawn = function(source: string)
				if not signal(false) then
					return
				end

				hub:AddToMenuStack(hub.Pages.CurrentPage)
				hub.HubBar.Visible = false
				hub:SwitchToPage(hub.ResetCharacterPage, false, nil, true)

				TelemetryService:LogCounter(MenuResetCharacterTelemetryConfig, {
					customFields = { source = source },
				})
			end,
			onResume = function(source: string)
				if v2.FFlagAddUILessMode then
					hub:SetVisibility(false, nil, nil, nil, source)
				else
					hub:SetVisibility(false)
				end

				if
					v2.FFlagAddUILessMode
					and v2.FIntAddUILessModeVariant ~= 0
					and hub.uiLessStore.getUILessModeEnabled(false)
				then
					hub.uiLessStore.setUIVisible(false)
				end

				RbxAnalyticsService:SetRBXEventStream(
					Constants.AnalyticsTargetName,
					Constants.AnalyticsResumeGameName,
					Constants.AnalyticsMenuActionName,
					{
						source = source,
						playsessionid = hub.playSessionId,
						universeid = tostring(game.GameId),
					}
				)

				TelemetryService:LogCounter(MenuResumeTelemetryConfig, {
					customFields = { source = source },
				})
			end,
		}
	end

	local function mountMenuButtons()
		if hub.BottomButtonFrameRoot then
			return
		end

		local experienceControlStore = hub:GetExperienceControlStore()

		hub.BottomButtonFrameRoot = ReactRoblox.createRoot(hub.BottomButtonFrame)
		hub.BottomButtonFrameRoot:render(React.createElement(MenuButtonsContainer, {
			onLeaveGame = experienceControlStore.onLeaveGame,
			onRespawn = experienceControlStore.onRespawn,
			onResume = experienceControlStore.onResume,
			setAddMenuKeyBindings = function(addMenuKeyBindings)
				hub.addMenuKeyBindings = addMenuKeyBindings
			end,
			setRemoveMenuKeyBindings = function(removeMenuKeyBindings)
				hub.removeMenuKeyBindings = removeMenuKeyBindings
			end,
			getVisibility = function()
				return hub.GetVisibility()
			end,
			getCanRespawn = experienceControlStore.getCanRespawn,
			currentPageChangeSignal =
				if Flags.FFlagAddTraversalHistoryReactMenuButtons then hub.CurrentPageSignal else nil,
			setResumeMenuButton = if v2.FFlagIEMFocusNavSupportNewButtons
				then function(p)
					hub.ResumeMenuButton = p
					if
						v2.FFlagIEMFocusNavSupportNewButtons
						and (
							not GuiService.SelectedCoreObject
							or not GuiService.SelectedCoreObject:IsDescendantOf(hub.Shield)
						)
					then
						GuiService.SelectedCoreObject = p
					end
				end
				else nil,
		}))
	end

	local function unmountMenuButtons() -- 3 equivalent calls inferred from this helper
		if hub.BottomButtonFrameRoot then
			hub.BottomButtonFrameRoot:unmount()
			hub.BottomButtonFrameRoot = nil
		end
	end

	local function createGui()
		local v3 = 0
		if Utility:IsSmallTouchScreen() then
			v3 = 5
		end

		hub.ClippingShield = Create("Frame")(
			{
				Name = "SettingsClippingShield",
				Size = udim_2,
				Position = udim,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				BackgroundTransparency = 1,
				Visible = true,
				ZIndex = 2,
				Parent = RobloxGui,
			}
		)

		hub.CanvasGroup = Create("CanvasGroup")(
			{
				Name = "CanvasGroup",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				GroupTransparency = 0,
				Visible = false,
				Parent = hub.ClippingShield,
			}
		)
		hub.Shield = Create("ImageButton")(
			{
				Name = "SettingsShield",
				Size = UDim2.new(1, 0, 1, 0),
				Position = SHIELD_INACTIVE_POSITION,
				BackgroundTransparency = backgroundTransparency,
				BackgroundColor3 = backgroundColor,
				BorderSizePixel = 0,
				Visible = false,
				Active = true,
				ZIndex = 2,
				Parent = hub.ClippingShield,
			}
		)
		hub.VRShield = Create("Frame")({
			Name = "VRBackground",
			Parent = hub.Shield,

			BackgroundColor3 = backgroundColor,
			BackgroundTransparency = backgroundTransparency,
			Position = UDim2.new(0, -4, 0, 24),
			Size = UDim2.new(1, 8, 1, -40),
			BorderSizePixel = 0,
			Visible = false,
		})

		local coreScriptVersionEnabled = game:GetEngineFeature("CoreScriptVersionEnabled")

		if coreScriptVersionEnabled then
			hub.VersionContainer = Create("ScrollingFrame")({
				Name = "VersionContainer",
				Parent = hub.Shield,

				CanvasSize = UDim2.new(0, 0, 0, yOffset),
				BackgroundColor3 = backgroundColor,
				BackgroundTransparency = backgroundTransparency,
				Position = UDim2.new(0, 0, 1, 0),
				Size = UDim2.new(1, 0, 0, yOffset),
				AnchorPoint = Vector2.new(0, 1),
				BorderSizePixel = 0,
				AutoLocalize = false,
				ScrollingDirection = Enum.ScrollingDirection.X,
				ScrollBarThickness = 0,
				ZIndex = 5,
				Visible = false,
			})
		else
			hub.VersionContainer = Create("Frame")({
				Name = "VersionContainer",
				Parent = hub.Shield,

				BackgroundColor3 = backgroundColor,
				BackgroundTransparency = backgroundTransparency,
				Position = UDim2.new(0, 0, 1, 0),
				Size = UDim2.new(1, 0, 0, yOffset),
				AnchorPoint = Vector2.new(0, 1),
				BorderSizePixel = 0,
				AutoLocalize = false,
				ZIndex = 5,
				Visible = false,
			})
		end

		local uiListLayout = Create("UIListLayout")({
			Name = "VersionContainer",
			Parent = hub.VersionContainer,

			Padding = UDim.new(0, 6),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		})

		local function addSizeToLabel(label) -- 8 equivalent calls inferred from this helper
			local udim = UDim2.new(0.2, -6, 1, 0)
			label.Size = coreScriptVersionEnabled and UDim2.new(0, label.TextBounds.X + 6, 0, yOffset) or udim
		end
		if v2.GetFFlagDisplayServerChannel() then
			hub.ServerChannelLabel = Create("TextLabel")({
				Name = "ServerChannelLabel",
				Parent = hub.VersionContainer,
				LayoutOrder = 3,
				BackgroundTransparency = 1,
				TextColor3 = Color3.new(1, 1, 1),
				TextSize = Theme.textSize(if v then 28 elseif Utility:IsSmallTouchScreen() then 14 else 20),
				Text = "Server Channel: ...",
				Font = Theme.font(Enum.Font.SourceSans, "SettingsHub"),
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				ZIndex = 5,
			})
			spawn(function()
				local result = "Server Channel: "
				if fFlagLocalizeVersionLabels then
					result = tryTranslate("InGame.HelpMenu.Label.ServerChannel", "Server Channel: ") -- inferred equivalent call
				end
				hub.ServerChannelLabel.Text = result .. GetServerChannelBlocking()
				addSizeToLabel(hub.ServerChannelLabel) -- inferred equivalent call
				hub.ServerChannelLabel.TextScaled = not (coreScriptVersionEnabled or hub.ServerChannelLabel.TextFits)
			end)
		end

		hub.ServerVersionLabel = Create("TextLabel")({
			Name = "ServerVersionLabel",
			Parent = hub.VersionContainer,
			LayoutOrder = 2,
			BackgroundTransparency = 1,
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = Theme.textSize(if v then 28 elseif Utility:IsSmallTouchScreen() then 14 else 20),
			Text = "Server Version: ...",
			Font = Theme.font(Enum.Font.SourceSans, "SettingsHub"),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 5,
		})
		spawn(function()
			local result = "Server Version: "
			if fFlagLocalizeVersionLabels then
				result = tryTranslate("InGame.HelpMenu.Label.ServerVersion", "Server Version: ") -- inferred equivalent call
			end
			hub.ServerVersionLabel.Text = result .. GetServerVersionBlocking() -- inferred equivalent call
			addSizeToLabel(hub.ServerVersionLabel) -- inferred equivalent call
			hub.ServerVersionLabel.TextScaled = not (coreScriptVersionEnabled or hub.ServerVersionLabel.TextFits)
		end)

		local result = "Client Version: "
		if fFlagLocalizeVersionLabels then
			result = tryTranslate("InGame.HelpMenu.Label.ClientVersion", "Client Version: ") -- inferred equivalent call
		end

		local robloxVersion = RunService:GetRobloxVersion()
		local success, result2 = pcall(function()
			return RunService.ClientGitHash
		end)

		if success then
			robloxVersion = string.format("%s (%.6s)", robloxVersion, result2)
		end

		hub.ClientVersionLabel = Create("TextLabel")({
			Name = "ClientVersionLabel",
			Parent = hub.VersionContainer,
			LayoutOrder = 1,
			BackgroundTransparency = 1,
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = Theme.textSize(if v then 28 elseif Utility:IsSmallTouchScreen() then 14 else 20),
			Text = result .. robloxVersion,
			Font = Theme.font(Enum.Font.SourceSans, "SettingsHub"),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 5,
		})
		addSizeToLabel(hub.ClientVersionLabel) -- inferred equivalent call
		hub.ClientVersionLabel.TextScaled = not (coreScriptVersionEnabled or hub.ClientVersionLabel.TextFits)

		hub.PlaceVersionLabel = Create("TextLabel")({
			Name = "PlaceVersionLabel",
			Parent = hub.VersionContainer,
			BackgroundTransparency = 1,
			LayoutOrder = 3,
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = Theme.textSize(if v then 28 elseif Utility:IsSmallTouchScreen() then 14 else 20),
			Text = "Place Version: ...",
			Font = Theme.font(Enum.Font.SourceSans, "SettingsHub"),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 5,
		})
		local function setPlaceVersionText()
			local result = "Place Version: "
			if fFlagLocalizeVersionLabels then
				result = tryTranslate("InGame.HelpMenu.Label.PlaceVersion", "Place Version: ") -- inferred equivalent call
			end
			hub.PlaceVersionLabel.Text = result .. GetPlaceVersionText() -- inferred equivalent call
			addSizeToLabel(hub.PlaceVersionLabel) -- inferred equivalent call
			hub.PlaceVersionLabel.TextScaled = not (coreScriptVersionEnabled or hub.PlaceVersionLabel.TextFits)
		end
		game:GetPropertyChangedSignal("PlaceVersion"):Connect(setPlaceVersionText)
		spawn(setPlaceVersionText)

		if not CachedPolicyService:IsSubjectToChinaPolicies() then
			hub.EnvironmentLabel = Create("TextLabel")({
				Name = "EnvironmentLabel",
				Parent = hub.VersionContainer,
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundTransparency = 1,
				TextColor3 = Color3.new(1, 1, 1),
				LayoutOrder = 4,
				TextSize = Theme.textSize(if v then 28 elseif Utility:IsSmallTouchScreen() then 14 else 20),
				Text = BaseUrl,
				Font = Theme.font(Enum.Font.SourceSans, "SettingsHub"),
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				ZIndex = 5,
				Visible = visible,
			})
			addSizeToLabel(hub.EnvironmentLabel) -- inferred equivalent call
			hub.EnvironmentLabel.TextScaled = not (coreScriptVersionEnabled or hub.EnvironmentLabel.TextFits)
		end

		if game:GetEngineFeature("GetPlaySessionIdEnabled") then
			local playSessionId = game:GetPlaySessionId()
			if playSessionId ~= "" then
				local text = "PlaySessionId: " .. playSessionId
				if RobloxTranslator then
					text = RobloxTranslator:FormatByKey("InGame.HelpMenu.Label.PlaySessionId", {
						RBX_STR = playSessionId,
					})
				end
				hub.PlaySessionIdLabel = Create("TextLabel")({
					Name = "PlaySessionIdLabel",
					Parent = hub.VersionContainer,
					BackgroundTransparency = 1,
					LayoutOrder = 5,
					TextColor3 = Color3.new(1, 1, 1),
					TextSize = Theme.textSize(if v then 28 elseif Utility:IsSmallTouchScreen() then 14 else 20),
					Text = text,
					Font = Theme.font(Enum.Font.SourceSans, "SettingsHub"),
					TextXAlignment = Enum.TextXAlignment.Center,
					TextYAlignment = Enum.TextYAlignment.Center,
					ZIndex = 5,
				})
				addSizeToLabel(hub.PlaySessionIdLabel) -- inferred equivalent call
				hub.PlaySessionIdLabel.TextScaled = not hub.PlaySessionIdLabel.TextFits
			end
		end

		local function getOverridesPlayerScripts()
			if v2.EngineFeaturePlayerScriptStatusProperty then
				local dict = {
					[0] = "Unknown",
					[1] = "v3 Custom",
					[2] = "v3 Default",
					[3] = "v1 Custom",
					[4] = "v2 Default",
					[5] = "v2 Custom",
				}

				return dict[StarterPlayer.PlayerModuleStatus]
			end

			local starterPlayerScripts = StarterPlayer:WaitForChild(
				"StarterPlayerScripts",
				if v2.FFlagRemoveLoadingTimeout then math.huge else nil
			)
			local playerScriptsLoader = starterPlayerScripts:FindFirstChild("PlayerScriptsLoader")
			local playerModule = starterPlayerScripts:FindFirstChild("PlayerModule")
			if playerModule and playerScriptsLoader and not playerModule.Archivable then
				if playerScriptsLoader.Archivable then
					if fFlagLocalizeVersionLabels then
						return tryTranslate("InGame.CommonUI.Label.PossiblyCustom", "Possibly Custom") -- inferred equivalent call
					end
					return "Possibly Custom"
				end

				if fFlagLocalizeVersionLabels then
					return tryTranslate("InGame.CommonUI.Label.Default", "Default") -- inferred equivalent call
				end
				return "Default"
			end

			local cameraScript = starterPlayerScripts:FindFirstChild("CameraScript")
			local controlScript = starterPlayerScripts:FindFirstChild("ControlScript")
			if cameraScript or controlScript then
				if fFlagLocalizeVersionLabels then
					return tryTranslate("InGame.CommonUI.Label.CustomOld", "Custom Old") -- inferred equivalent call
				end
				return "Custom Old"
			end

			if fFlagLocalizeVersionLabels then
				return tryTranslate("InGame.CommonUI.Label.Custom", "Custom") -- inferred equivalent call
			end
			return "Custom"
		end

		hub.OverridesPlayerScriptsLabel = Create("TextLabel")({
			Name = "OverridesPlayerScriptsLabel",
			Parent = hub.VersionContainer,
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			TextColor3 = Color3.new(1, 1, 1),
			LayoutOrder = 5,
			TextSize = Theme.textSize(if v then 28 elseif Utility:IsSmallTouchScreen() then 14 else 20),
			Text = "PlayerScripts: ",
			Font = Theme.font(Enum.Font.SourceSans, "SettingsHub"),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 5,
			Visible = false,
		})

		spawn(function()
			local PlayerPermissionsModule = require(RobloxGui.Modules.PlayerPermissionsModule)
			if not Players.LocalPlayer then
				Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
			end
			if v2.FFlagWaitPlayerModuleStatus and StarterPlayer.PlayerModuleStatus == 0 then
				StarterPlayer:GetPropertyChangedSignal("PlayerModuleStatus"):Wait()
			end

			local result = "PlayerScripts: "
			if fFlagLocalizeVersionLabels then
				result = tryTranslate("InGame.HelpMenu.Label.PlayerScripts", "PlayerScripts: ") -- inferred equivalent call
			end

			local overridesPlayerScripts = getOverridesPlayerScripts()

			local defaultPlayerScripts
			if v2.EngineFeaturePlayerScriptStatusProperty then
				defaultPlayerScripts = overridesPlayerScripts == "v3 Default"
			else
				defaultPlayerScripts = overridesPlayerScripts == "Default"
			end
			RbxAnalyticsService:setRBXEventStream(
				Constants.AnalyticsTargetName,
				"player_scripts_status",
				"player_scripts_status_action",
				{
					defaultPlayerScripts = defaultPlayerScripts,
					placeID = tostring(game.PlaceId),
					rawValue =
						if v2.GetFFlagNewEventIngestPlayerScriptsDimensions() then overridesPlayerScripts else nil,
					context = v2.GetFFlagNewEventIngestPlayerScriptsDimensions() and "IGMv1" or nil,
				}
			)

			hub.OverridesPlayerScriptsLabel.Text = result .. overridesPlayerScripts
			hub.OverridesPlayerScriptsLabel.Visible = visible
				or PlayerPermissionsModule.IsPlayerAdminAsync(Players.LocalPlayer)
			addSizeToLabel(hub.OverridesPlayerScriptsLabel) -- inferred equivalent call
			hub.OverridesPlayerScriptsLabel.TextScaled = not (coreScriptVersionEnabled or hub.OverridesPlayerScriptsLabel.TextFits)
		end)

		if coreScriptVersionEnabled then
			local result3 = "Client CoreScript Version: "
			if fFlagLocalizeVersionLabels then
				result3 = tryTranslate("InGame.HelpMenu.Label.ClientCoreScriptVersion", "Client CoreScript Version: ") -- inferred equivalent call
			end
			hub.CoreScriptVersionLabel = Create("TextLabel")({
				Name = "CoreScriptVersionLabel",
				Parent = hub.VersionContainer,
				LayoutOrder = 6,
				BackgroundTransparency = 1,
				TextColor3 = Color3.new(1, 1, 1),
				TextSize = Theme.textSize(if v then 28 elseif Utility:IsSmallTouchScreen() then 14 else 20),
				Text = result3 .. RunService:GetCoreScriptVersion(),
				Font = Theme.font(Enum.Font.SourceSans, "SettingsHub"),
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				ZIndex = 5,
			})
			addSizeToLabel(hub.CoreScriptVersionLabel) -- inferred equivalent call

			local versionContainer = hub.VersionContainer
			uiListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
				versionContainer.CanvasSize = UDim2.new(0, uiListLayout.AbsoluteContentSize.X, 0, yOffset)
			end)
		end

		hub.Modal = Create("TextButton")(
			{
				Name = "Modal",
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 0, 1, -1),
				Size = UDim2.new(1, 0, 1, 0),
				Modal = true,
				Text = "",
				Parent = hub.Shield,
				Selectable = false,
			}
		)
		if v2.FFlagSettingsHubIndependentBackgroundVisibility then
			hub.DarkenBackground = Create("ImageButton")(
				{
					Name = "DarkenBackground",
					ZIndex = hub.Shield.ZIndex - 1,
					BackgroundTransparency = 1,
					BackgroundColor3 = if v2.isInExperienceUIVREnabled
						then hub.SettingsUIDelegate:getDarkBackgroundTheme().Color
						else Theme.color("DarkenBackground"),
					Size = UDim2.new(1, 0, 1, 0),
					Parent = hub.ClippingShield,
					AutoButtonColor = false,
					Visible = false,
				}
			)
		else
			hub.DarkenBackground = Create("Frame")(
				{
					Name = "DarkenBackground",
					ZIndex = hub.Shield.ZIndex - 1,
					BackgroundTransparency = 1,
					BackgroundColor3 = Theme.color("DarkenBackground"),
					Size = UDim2.new(1, 0, 1, 0),
					Parent = hub.ClippingShield,
				}
			)
		end
		local menuContainerPosition = Theme.MenuContainerPosition(hub.SettingsUIDelegate)
		hub.MenuContainer = Create("ImageButton")(
			{
				Name = "MenuContainer",
				ZIndex = hub.Shield.ZIndex,
				BackgroundTransparency = Theme.transparency("MenuContainer", 1),
				BackgroundColor3 = Theme.color("MenuContainer"),
				Position = menuContainerPosition.Position,
				Size = menuContainerPosition.Size,
				AnchorPoint = menuContainerPosition.AnchorPoint,
				AutomaticSize = menuContainerPosition.AutomaticSize,
				Parent = hub.Shield,
			}
		)
		hub.ReactPage.Parent = hub.MenuContainer

		hub.Page = Create("Frame")(
			{
				Name = "Page",
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.XY,
				Parent = hub.MenuContainer,
			}
		)
		hub.Page.SelectionGroup = true
		hub.Page.SelectionBehaviorUp = Enum.SelectionBehavior.Stop
		hub.Page.SelectionBehaviorDown = Enum.SelectionBehavior.Stop
		hub.Page.SelectionBehaviorLeft = Enum.SelectionBehavior.Stop
		hub.Page.SelectionBehaviorRight = Enum.SelectionBehavior.Stop

		local page = hub.Page
		hub.MenuContainerPadding = Create("UIPadding")({ Parent = page })
		if not v then
			local guiInset = GuiService:GetGuiInset()
			local _ = guiInset.Y

			hub.MenuContainerPadding.PaddingTop = UDim.new(0, 0)
		end

		local hubPadding = Theme.HubPadding()
		hub.MenuContainer.AutoButtonColor = false
		hub.MenuContainerPadding.PaddingLeft = hubPadding.PaddingLeft
		hub.MenuContainerPadding.PaddingRight = hubPadding.PaddingRight
		hub.MenuContainerPadding.PaddingBottom = hubPadding.PaddingBottom
		hub.MenuContainerPadding.PaddingTop = hubPadding.PaddingTop

		Create("UICorner")(
			{
				CornerRadius = Theme.MenuContainerCornerRadius,
				Parent = hub.MenuContainer,
			}
		)

		local function fn(p)
			hub.hasMicPermissions = p.hasMicPermissions
			hub.isFetchingMicPermissions = false
		end
		getCamMicPermissions(fn, nil, true)

		hub.SettingsShowSignal:connect(function(flag)
			if flag then
				if default:IsSeamlessVoice() and not default.voiceUIVisible then
					if v2.FFlagVoiceRewarmTelemetry then
						local connectDisconnectButtonAnalyticsData, v, v4, v5 = default:GetConnectDisconnectButtonAnalyticsData(true)
						default.Analytics:reportJoinVoiceButtonEventWithVoiceSessionId(
							"shown",
							connectDisconnectButtonAnalyticsData,
							v,
							v4,
							v5,
							default.joinVoiceButtonContext
						)
					else
						default.Analytics:reportJoinVoiceButtonEventWithVoiceSessionId(
							"shown",
							default:GetConnectDisconnectButtonAnalyticsData(true)
						)
					end
				elseif default:IsSeamlessVoice() and default.voiceUIVisible then
					default.Analytics:reportLeaveVoiceButtonEvent(
						"shown",
						default:GetConnectDisconnectButtonAnalyticsData(true)
					)
				end

				if default:UserVoiceEnabled() and hub.isFetchingMicPermissions then
					return
				end

				local userOnlyEligibleForVoice = default:UserOnlyEligibleForVoice()
					or default:UserVoiceEnabled() and not hub.hasMicPermissions

				if not userOnlyEligibleForVoice then
					return
				end
			end
		end)

		hub.MenuListLayout = Create("UIListLayout")(
			{
				Name = "MenuListLayout",
				FillDirection = Enum.FillDirection.Vertical,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Parent = page,
			}
		)

		hub.HubBar = Create("ImageLabel")(
			{
				Name = "HubBar",
				BackgroundColor3 = Theme.color("HubBarContainer"),
				BackgroundTransparency = Theme.transparency("HubBarContainerTransparency"),
				ZIndex = hub.Shield.ZIndex + 1,
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(0.5, 0),
				LayoutOrder = 0,
				Parent = page,
			}
		)
		if not isSideSheetEnabled then
			Create("Frame")(
				{
					BackgroundColor3 = Theme.color("Divider"),
					BackgroundTransparency = Theme.transparency("Divider"),
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 1),
					Position = UDim2.new(0, 0, 1, 0),
					AnchorPoint = Vector2.new(0, 1),
					Parent = hub.HubBar,
				}
			)
		end

		if isSideSheetEnabled then
			hub.PageTitleHeader = Create("Frame")(
				{
					Name = "PageTitleHeader",
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 1, 0),
					LayoutOrder = 0,
					Parent = hub.HubBar,
					ZIndex = hub.Shield.ZIndex + 1,
				}
			)
			Create("UIPadding")(
				{
					PaddingLeft = UDim.new(0, 12),
					PaddingRight = UDim.new(0, 12),
					Parent = hub.PageTitleHeader,
				}
			)
			hub.PageTitleLabel = Create("TextLabel")(
				{
					Name = "Title",
					BackgroundTransparency = 1,
					Size = UDim2.new(1, -36, 0, 0),
					Position = UDim2.new(0, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0, 0.5),
					AutomaticSize = Enum.AutomaticSize.Y,
					Text = "",
					TextXAlignment = Enum.TextXAlignment.Left,
					TextColor3 = Color3.new(1, 1, 1),
					Font = Theme.font(Enum.Font.SourceSansBold, "Confirmation"),
					FontSize = Theme.fontSize(Enum.FontSize.Size36, "Confirmation"),
					Parent = hub.PageTitleHeader,
				}
			)
		end
		hub.HubBarListLayout = Create("UIListLayout")(
			{
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Parent = hub.HubBar,
			}
		)
		local v4 = v2.FFlagMoveTraversalButtonToSideSheet and isSideSheetEnabled
		if not v2.FFlagAddTraversalBackButton then
			if v2.EngineFeatureTeleportHistoryButtons then
				hub.BackBarRef = Roact.createRef()
				hub.FrontBarRef = Roact.createRef()
				hub.BackBar = Roact.createElement(
					RoactAppExperiment.Provider,
					{ value = IXPService },
					{
						AppStyleProvider = Roact.createElement(appStyleProvider, {
							style = { themeName = dark },
						}, {
							ButtonsFrame = Roact.createElement("Frame", {
								BackgroundTransparency = 1,
								LayoutOrder = -1,
								AutomaticSize = Enum.AutomaticSize.Y,
								Size = UDim2.new(1, 0, 0, 0),
							}, {
								BackButton = if not v4
									then Roact.createElement(MenuBackButton, {
										BackBarRef = hub.BackBarRef,
										HubBar = hub.HubBar,
										LayoutOrder = 1,
									})
									else nil,

								FrontButton = Roact.createElement(MenuFrontButton, {
									FrontBarRef = hub.FrontBarRef,
									HubBar = hub.HubBar,
									LayoutOrder = 2,
								}),
							}),
						}),
					}
				)
				Roact.mount(hub.BackBar, page, "BackBar")
			elseif not v4 then
				hub.BackBarRef = Roact.createRef()
				hub.BackBar = Roact.createElement(RoactAppExperiment.Provider, {
					value = IXPService,
				}, {
					AppStyleProvider = Roact.createElement(appStyleProvider, {
						style = { themeName = dark },
					}, {
						BackButton = Roact.createElement(MenuBackButton, {
							BackBarRef = hub.BackBarRef,
							HubBar = hub.HubBar,
						}),
					}),
				})
				Roact.mount(hub.BackBar, page, "BackBar")
			end
		end

		if Utility:IsSmallTouchScreen() then
			hub.HubBar.Size = UDim2.new(0, RobloxGui.AbsoluteSize.X - 100, 0, 50)
			hub.HubBar.Position = UDim2.new(0.5, 0, 0, 6)
		elseif v then
			hub.HubBar.Size = UDim2.new(0, 1200, 0, 100)
			hub.HubBar.Position = UDim2.new(0.5, 0, 0.1, 0)
		else
			hub.HubBar.Size = UDim2.new(0, InGameMenu.HubBarWidth, 0, InGameMenu.HubBarHeight)
			hub.HubBar.Position = UDim2.new(0.5, 0, 0.1, 0)
		end

		hub.VoiceRecordingIndicatorFrame = Create("Frame")(
			{
				Size = if v2.ChromeEnabled then UDim2.new(1, 0, 0, 100) else UDim2.fromOffset(0, 100),
				Position = UDim2.new(0, 0, 0, 0),
				Parent = hub.HubBar,
				BackgroundTransparency = 1,
			}
		)
		hub.VoiceRecordingText = Create("TextLabel")(
			{
				Parent = hub.VoiceRecordingIndicatorFrame,
				Text = "",
				Visible = false,
				Position = UDim2.new(0, 60, 0, 0),
				TextSize = 12,
				Font = AppFonts.default:getMedium(),
				Size = UDim2.fromScale(1, 1),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
			}
		)
		if Utility:IsSmallTouchScreen() then
			hub.VoiceRecordingText.Size = UDim2.fromScale(1, 1)
			hub.VoiceRecordingText.AnchorPoint = Vector2.new(0, 0)
			if v2.ChromeEnabled then
				hub.VoiceRecordingText.TextXAlignment = Enum.TextXAlignment.Right
				hub.VoiceRecordingText.Position = UDim2.new(0, 0, 0, -60)
			else
				hub.VoiceRecordingText.Position = UDim2.new(0, 60, 0, -60)
			end
		elseif v then
			hub.VoiceRecordingText.AnchorPoint = Vector2.new(0, 1)
			if v2.ChromeEnabled then
				hub.VoiceRecordingText.TextXAlignment = Enum.TextXAlignment.Right
				hub.VoiceRecordingText.Size = UDim2.new(1, 0, 0, 100)
				hub.VoiceRecordingText.Position = UDim2.new(0, 0, 0.1, 0)
			else
				hub.VoiceRecordingText.Size = UDim2.new(0, 1200, 0, 100)
				hub.VoiceRecordingText.Position = UDim2.new(0.5, 0, 0.1, 0)
			end
		else
			hub.VoiceRecordingText.AnchorPoint = Vector2.new(0, 1)
			if v2.ChromeEnabled then
				hub.VoiceRecordingText.TextXAlignment = Enum.TextXAlignment.Right
				hub.VoiceRecordingText.Size = UDim2.new(1, 0, 0, 60)
				hub.VoiceRecordingText.Position = UDim2.new(0, 0, 0.1, 0)
			else
				hub.VoiceRecordingText.Size = UDim2.new(0, InGameMenu.HubBarWidth, 0, InGameMenu.HubBarHeight)
				hub.VoiceRecordingText.Position = UDim2.new(0.5, 0, 0.1, 0)
			end
		end

		hub.voiceRecordingIndicatorTextMotor = Otter.createSingleMotor(0)
		hub.voiceRecordingIndicatorTextMotor:onStep(function(textTransparency)
			hub.VoiceRecordingText.TextTransparency = textTransparency
		end)

		spawn(function()
			RunService:BindToRenderStep("VoiceRecordingIndicator", 1, function()
				if
					hub.isMuted ~= nil
					and hub.lastVoiceRecordingIndicatorTextUpdated ~= nil
					and tick() - hub.lastVoiceRecordingIndicatorTextUpdated >= 5
					and hub.isMuted
				then
					hub.voiceRecordingIndicatorTextMotor:setGoal(Otter.spring(1, options))
					hub.voiceRecordingIndicatorTextMotor:start()
				end
			end)
		end)

		hub.PageViewClipper = Create("Frame")(
			{
				Name = "PageViewClipper",
				BackgroundTransparency = 1,
				Size = UDim2.new(
					hub.HubBar.Size.X.Scale,
					hub.HubBar.Size.X.Offset,
					1,
					-hub.HubBar.Size.Y.Offset - hub.HubBar.Position.Y.Offset - v3
				),
				Position = UDim2.new(
					hub.HubBar.Position.X.Scale,
					hub.HubBar.Position.X.Offset,
					hub.HubBar.Position.Y.Scale,
					hub.HubBar.Position.Y.Offset + hub.HubBar.Size.Y.Offset + 1
				),
				AnchorPoint = Vector2.new(0.5, 0),
				ClipsDescendants = true,
				LayoutOrder = 1,
				Parent = page,
				SelectionGroup = true,
				SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
				SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
				SelectionBehaviorDown = Enum.SelectionBehavior.Escape,
				SelectionBehaviorUp = Enum.SelectionBehavior.Escape,
			}
		)

		if v2.FFlagEnableConsoleExpControls and v2.ChromeEnabled then
			hub.PageViewPadding = Create("UIPadding")({ Parent = hub.PageViewClipper })
			local Service = require(RobloxGui.Modules.Chrome.Service)
			Service:onShortcutBarChanged():connect(function()
				if Utility:IsSmallTouchScreen() and Service:getCurrentShortcutBar():get() ~= nil then
					hub.PageViewPadding.PaddingBottom = UDim.new(0, Theme.ExtraPageBottomPaddingMobile)
					return
				end
				hub.PageViewPadding.PaddingBottom = UDim.new(0, 0)
			end)
		end

		hub.PageView = Create("ScrollingFrame")(
			{
				Name = "PageView",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 2),
				Size = UDim2.new(1, 0, 1, -20),
				CanvasSize = UDim2.new(1, 0, 1, 0),
				ZIndex = hub.Shield.ZIndex,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Selectable = false,
				ScrollBarThickness = Theme.DefaultScrollBarThickness,
				Parent = hub.PageViewClipper,
			}
		)
		hub.PageView.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar

		hub.PageViewInnerFrame = Create("Frame")(
			{
				Name = "PageViewInnerFrame",
				Position = UDim2.new(0, 0, 0, 0),
				Size = UDim2.new(1, 0, 1, 0),
				ZIndex = hub.Shield.ZIndex,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Selectable = false,
				Parent = hub.PageView,
				LayoutOrder = 1,
			}
		)
		Create("UIPadding")(
			{
				PaddingTop = UDim.new(0, 5),
				Parent = hub.PageViewInnerFrame,
			}
		)
		hub.InnerCanvasGroupShow = Create("CanvasGroup")(
			{
				Name = "InnerCanvasGroupShow",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				GroupTransparency = 0,
				Visible = false,
				Parent = hub.PageViewInnerFrame,
			}
		)
		hub.InnerCanvasGroupHide = Create("CanvasGroup")(
			{
				Name = "InnerCanvasGroupHide",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				GroupTransparency = 0,
				Visible = false,
				Parent = hub.PageViewInnerFrame,
			}
		)
		if UserInputService.MouseEnabled then
			hub.PageViewClipper.Size = UDim2.new(
				hub.HubBar.Size.X.Scale,
				hub.HubBar.Size.X.Offset,
				0.5,
				-(hub.HubBar.Position.Y.Offset - hub.HubBar.Size.Y.Offset)
			)
		end

		hub.BottomButtonFrame = Create("Frame")(
			{
				Name = "BottomButtonFrame",
				Size = hub.HubBar.Size,
				Position = UDim2.new(
					0.5,
					-hub.HubBar.Size.X.Offset / 2,
					1 - hub.HubBar.Position.Y.Scale - hub.HubBar.Size.Y.Scale,
					-hub.HubBar.Position.Y.Offset - hub.HubBar.Size.Y.Offset
				),
				ZIndex = hub.Shield.ZIndex + 1,
				BackgroundTransparency = 1,
				LayoutOrder = 2,
				Parent = page,
				Selectable = false,
				SelectionGroup = true,
				SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
				SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
				SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
			}
		)
		local function fn2(source)
			if v2.FFlagAddUILessMode then
				setVisibilityInternal(false, nil, nil, nil, source)
			else
				setVisibilityInternal(false)
			end

			if
				v2.FFlagAddUILessMode
				and v2.FIntAddUILessModeVariant ~= 0
				and hub.uiLessStore.getUILessModeEnabled(false)
			then
				hub.uiLessStore.setUIVisible(false)
			end

			RbxAnalyticsService:SetRBXEventStream(
				Constants.AnalyticsTargetName,
				Constants.AnalyticsResumeGameName,
				Constants.AnalyticsMenuActionName,
				{
					source = source,
					playsessionid = hub.playSessionId,
					universeid = tostring(game.GameId),
				}
			)
			GuiService.SelectedCoreObject = nil
		end

		if isSideSheetEnabled then
			hub.PageTitleCloseButton = Utility:MakeStyledImageButton(
				"PageTitleClose",
				"rbxasset://textures/ui/InspectMenu/x.png",
				UDim2.new(0, 40, 0, 40),
				UDim2.new(0, 16, 0, 16),
				function()
					fn2(Constants.AnalyticsResumeXButtonSource)
				end,
				nil,
				hub,
				"DefaultButton"
			)
			hub.PageTitleCloseButton.AnchorPoint = Vector2.new(1, 0.5)
			hub.PageTitleCloseButton.Position = UDim2.new(1, 0, 0.5, 0)

			local border = hub.PageTitleCloseButton:FindFirstChild("Border")
			if border then
				border.Parent = nil
			end

			hub.PageTitleCloseButton.Parent = hub.PageTitleHeader
		end

		if Utility:IsSmallTouchScreen() then
			hub.BottomButtonFrame.Size = UDim2.new(1, 0, 0, 80)
		end

		hub.MenuListLayout = Create("UIListLayout")(
			{
				Padding = UDim.new(0, 12),
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Parent = hub.BottomButtonFrame,
			}
		)

		local function recordShieldCloseSourceBesideSideSheet() -- 2 equivalent calls inferred from this helper
			if
				not (
					FFlagKeepSideSheetOpenBesideMenu
					and hub.Visible
					and getSideSheetVisibility()
					and getHasRoomForPeoplePage()
				)
			then
				return
			end

			local currentPageName = getCurrentPageName() -- inferred equivalent call
			if doesMenuPageCloseSideSheet(currentPageName) then
				return
			end

			hub._sideSheetCloseSource = Source.Shield
		end

		if v2.FFlagEnableSystemScrimInSettingsHub then
			local systemScrimSignalStore = require(CorePackages.Workspace.Packages.SystemScrim).SystemScrimSignalStore(false)
			local function fn3() -- 2 equivalent calls inferred from this helper
				return v2.FFlagSettingsHubIndependentBackgroundVisibility
					and InExperienceAppChatModal:getVisible()
					and hub.DarkenBackground.Visible
			end
			systemScrimSignalStore.backgroundScrimActivated.Event:Connect(function()
				if v2.FFlagSideSheetScrimCoversSafeZone then
					local scrimTapAction = sideSheetSystemScrimPolicy.getScrimTapAction(
						hub.Visible,
						hub._isDarkenBackgroundHeldForSideSheet == true,
						fn3() -- inferred equivalent call
					)

					if scrimTapAction == "CloseSideSheet" then
						toggleSideSheet(false)
						logSidesheetClosed(Source.Shield)
						return
					elseif scrimTapAction == "CloseStandaloneChat" then
						InExperienceAppChatModal.default:setVisible(false)
						return
					elseif scrimTapAction == "Ignore" then
						return
					end
				end
				recordShieldCloseSourceBesideSideSheet() -- inferred equivalent call
				hub:GetExperienceControlStore().onResume(Constants.AnalyticsResumeShieldSource)
			end)

			if v2.FFlagSideSheetScrimCoversSafeZone then
				systemScrimSignalStore.setTransparency(1)
				systemScrimSignalStore.setAutoDismiss(false)
				function hub._updateSystemScrimVisibility()
					systemScrimSignalStore.setVisibility(
						sideSheetSystemScrimPolicy.shouldShowSystemScrim(
							hub.Shield.Visible,
							hub._isDarkenBackgroundHeldForSideSheet == true,
							fn3() -- inferred equivalent call
						)
					)
				end
				hub.Shield:GetPropertyChangedSignal("Visible"):Connect(hub._updateSystemScrimVisibility)

				hub.DarkenBackground:GetPropertyChangedSignal("Visible"):Connect(hub._updateSystemScrimVisibility)
				InExperienceAppChatModal.default.visibilitySignal.Event:Connect(hub._updateSystemScrimVisibility)
				hub._updateSystemScrimVisibility()
			else
				hub.Shield:GetPropertyChangedSignal("Visible"):Connect(function()
					systemScrimSignalStore.setTransparency(1)
					systemScrimSignalStore.setAutoDismiss(true)
					systemScrimSignalStore.setVisibility(hub.Shield.Visible)
				end)
			end
		end

		hub.Shield.Activated:Connect(function()
			recordShieldCloseSourceBesideSideSheet() -- inferred equivalent call
			hub:GetExperienceControlStore().onResume(Constants.AnalyticsResumeShieldSource)
		end)

		if v2.FFlagSettingsHubIndependentBackgroundVisibility then
			hub.DarkenBackground.Activated:Connect(function()
				if FFlagKeepSideSheetOpenBesideMenu and hub._isDarkenBackgroundHeldForSideSheet then
					if hub.Visible then
						hub._sideSheetCloseSource = Source.Shield
						hub:GetExperienceControlStore().onResume(Constants.AnalyticsResumeShieldSource)
					else
						toggleSideSheet(false)
						logSidesheetClosed(Source.Shield)
					end
					return
				end
				hub:GetExperienceControlStore().onResume(Constants.AnalyticsResumeShieldSource)
				InExperienceAppChatModal.default:setVisible(false)
			end)
		end

		if v2.FFlagAddSwitchTabHintsToIEM then
			local function MountSwitchTabHint(props)
				local frame = Create("Frame")({
					Name = "SwitchTabHintContainer",
					Size = UDim2.fromScale(0, 1),
					BackgroundTransparency = 1,
					AutomaticSize = Enum.AutomaticSize.X,
					LayoutOrder = props.layoutOrder,
					Parent = props.parent,
				})

				local root = ReactRoblox.createRoot(frame)
				root:render(React.createElement(
					React.Fragment,
					nil,
					React.createElement("UIListLayout", {
						Name = "SwitchTabHintCenterAlign",
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
					}),
					React.createElement(FoundationProvider, {
						colorMode = Foundation.Enums.ColorMode.Dark,
						device = Utils.getDeviceType(),
					}, {
						["SwitchTabHint" .. props.keycode.Name] = React.createElement(SwitchTabHint, {
							keycode = props.keycode,
						}),
					})
				))
			end

			hub.TabHeaderContainer = Create("Frame")({
				Name = "TabHeaderContainer",
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Parent = hub.HubBar,
				Visible = not isSideSheetEnabled,
			})

			hub.TabHeaderContainerListLayout = Create("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalFlex = Enum.UIFlexAlignment.Fill,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Parent = hub.TabHeaderContainer,
			})

			MountSwitchTabHint({
				keycode = Enum.KeyCode.ButtonL1,
				parent = hub.TabHeaderContainer,
				layoutOrder = -999,
			})
			MountSwitchTabHint({
				keycode = Enum.KeyCode.ButtonR1,
				parent = hub.TabHeaderContainer,
				layoutOrder = 999,
			})
		end

		hub.HubBarContainer = Create("ImageLabel")(
			{
				Name = "HubBarContainer",
				ZIndex = hub.Shield.ZIndex + 2,
				BorderSizePixel = 0,
				BackgroundColor3 = Theme.color("HubBarContainer"),
				BackgroundTransparency = Theme.transparency("HubBarContainerTransparency"),
				Size = UDim2.new(1, 0, 1, 0),
				Position = UDim2.new(0, 0, 0, 0),
				Parent = if v2.FFlagAddSwitchTabHintsToIEM then hub.TabHeaderContainer else hub.HubBar,
				Selectable = if v2.FFlagIEMTabFocusNav then false else nil,
				SelectionGroup = if v2.FFlagIEMTabFocusNav then true else nil,
				SelectionBehaviorUp = if v2.FFlagIEMTabFocusNav then Enum.SelectionBehavior.Stop else nil,
				SelectionBehaviorLeft = if v2.FFlagIEMTabFocusNav then Enum.SelectionBehavior.Stop else nil,
				SelectionBehaviorRight = if v2.FFlagIEMTabFocusNav then Enum.SelectionBehavior.Stop else nil,
			}
		)
		hub.HubBar.ImageTransparency = 1
		hub.HubBarListLayout.Parent = hub.HubBarContainer

		if isSubjectToDesktopPolicies() then
			hub.FullScreenTitleBar = SettingsFullScreenTitleBar.mount({}, hub.Shield, "FullScreenTitleBar")
		end

		local function cameraViewportChanged() -- 1 equivalent call inferred from this helper
			Theme.viewportResized()
			Utility:FireOnResized()
		end

		local viewportSizeChangedConnection
		local function onWorkspaceChanged(kind: string) -- 1 equivalent call inferred from this helper
			if kind == "CurrentCamera" then
				cameraViewportChanged() -- inferred equivalent call
				if viewportSizeChangedConnection then viewportSizeChangedConnection:disconnect() end
				viewportSizeChangedConnection = workspace.CurrentCamera
					:GetPropertyChangedSignal("ViewportSize")
					:Connect(cameraViewportChanged)
			end
		end
		onWorkspaceChanged("CurrentCamera") -- inferred equivalent call

		workspace.Changed:Connect(onWorkspaceChanged)
	end

	local function isSideSheetPairedWithPeoplePage() -- 8 equivalent calls inferred from this helper
		return FFlagSideSheetOpenPeoplePage and getDidSideSheetOpenWithPeoplePage()
	end

	local function shouldUseSideSheetPeoplePageLayout() -- 4 equivalent calls inferred from this helper
		return isSideSheetPairedWithPeoplePage() and getSideSheetVisibility() and getIsPeoplePageOpen() -- inferred equivalent call
	end

	local function shouldInsetMenuForSideSheet(): boolean
		if shouldUseSideSheetPeoplePageLayout() then -- inferred equivalent call
			return true
		end
		if not FFlagKeepSideSheetOpenBesideMenu or not isSideSheetEnabled then
			return false
		end
		if not getSideSheetVisibility() or not hub.Visible or not getHasRoomForPeoplePage() then
			return false
		end
		local currentPageName = getCurrentPageName() -- inferred equivalent call
		return not doesMenuPageCloseSideSheet(currentPageName)
	end

	local function shouldShowSettingsHubModal() -- 2 equivalent calls inferred from this helper
		if FFlagKeepSideSheetOpenBesideMenu then
			return hub.Visible and not shouldInsetMenuForSideSheet()
		end
		return hub.Visible and not shouldUseSideSheetPeoplePageLayout() -- inferred equivalent call
	end

	local function publishIsMenuShownBesideSideSheet() -- 2 equivalent calls inferred from this helper
		setIsMenuShownBesideSideSheet(shouldInsetMenuForSideSheet() and not shouldUseSideSheetPeoplePageLayout()) -- inferred equivalent call
	end

	local function getShieldOpenTweenTime(shieldOpenAnimationTweenTime: number) -- 2 equivalent calls inferred from this helper
		if not isSideSheetPairedWithPeoplePage() or not getSideSheetVisibility() then -- inferred equivalent call
			return shieldOpenAnimationTweenTime
		end

		return getSideSheetAnimationDuration()
	end

	local function shouldCloseShieldWithSideSheet(flag: boolean?) -- 9 equivalent calls inferred from this helper
		if flag ~= nil then
			return flag
		end
		return shouldUseSideSheetPeoplePageLayout() -- inferred equivalent call
	end

	local function getShieldCloseTweenTime(shieldCloseAnimationTweenTime: number, flag: boolean?) -- 2 equivalent calls inferred from this helper
		if not shouldCloseShieldWithSideSheet(flag) then -- inferred equivalent call
			return shieldCloseAnimationTweenTime
		end

		return getSideSheetAnimationDuration()
	end

	local function getSideSheetMenuInset() -- 2 equivalent calls inferred from this helper
		local v
		if FFlagKeepSideSheetOpenBesideMenu then
			v = shouldInsetMenuForSideSheet()
		else
			v = shouldCloseShieldWithSideSheet(nil) -- inferred equivalent call
		end

		if not v then
			return 0
		end

		local sideSheetDrawerWidth = getSideSheetDrawerWidth()
		if flag2 and sideSheetDrawerWidth <= 0 then
			return NominalSideSheetWidth
		end
		return sideSheetDrawerWidth
	end

	local function constrainMenuWidthForSideSheet(p: number): number -- 4 equivalent calls inferred from this helper
		local sideSheetMenuInset = getSideSheetMenuInset() -- inferred equivalent call
		if sideSheetMenuInset <= 0 then
			return p
		end

		local hubPadding = Theme.HubPadding()
		local sideSheetMenuPageWidth = getSideSheetMenuPageWidth(
			RobloxGui.AbsoluteSize.X,
			sideSheetMenuInset,
			hubPadding.PaddingLeft.Offset + hubPadding.PaddingRight.Offset
		)

		return math.max(150, math.min(p, sideSheetMenuPageWidth))
	end

	local function getSideSheetMenuReservedHeight(p: number, offset: number) -- 1 equivalent call inferred from this helper
		local hubPadding = Theme.HubPadding()
		return p + hubPadding.PaddingTop.Offset + hubPadding.PaddingBottom.Offset + offset
	end

	local function applySideSheetLayoutToMenuContainer(position: UDim2, anchorPoint: Vector2): (UDim2, Vector2) -- 3 equivalent calls inferred from this helper
		local sideSheetMenuInset = getSideSheetMenuInset() -- inferred equivalent call
		if sideSheetMenuInset <= 0 then
			return position, anchorPoint
		end

		local halfSideSheetMenuInset = sideSheetMenuInset / 2

		return
			UDim2.new(position.X.Scale, position.X.Offset + halfSideSheetMenuInset, 0.5, 0),
			Vector2.new(anchorPoint.X, 0.5)
	end

	local function applySharedMenuContainer(guiObject)
		local besideSideSheetWindowArea
		if FFlagKeepSideSheetOpenBesideMenu and shouldInsetMenuForSideSheet() then
			besideSideSheetWindowArea = getBesideSideSheetWindowArea()
		end
		if besideSideSheetWindowArea == nil then
			if FFlagKeepSideSheetOpenBesideMenu then
				hub.MenuContainer.AutomaticSize = guiObject.AutomaticSize
			end
			local v, v3 = applySideSheetLayoutToMenuContainer(guiObject.Position, guiObject.AnchorPoint) -- inferred equivalent call
			return v, v3, guiObject.Size
		end

		local vector = hub.ClippingShield.AbsolutePosition
			- GuiService:GetInsetArea(Enum.ScreenInsets.DeviceSafeInsets).Min
		hub.MenuContainer.AutomaticSize = Enum.AutomaticSize.None
		return
			UDim2.fromOffset(
				besideSideSheetWindowArea.position.X - vector.X,
				besideSideSheetWindowArea.position.Y - vector.Y
			),
			Vector2.zero,
			UDim2.fromOffset(besideSideSheetWindowArea.size.X, besideSideSheetWindowArea.size.Y)
	end

	local function onScreenSizeChanged(flag: boolean?)
		if
			FFlagClosePeoplePageWhenNoRoomBesideSideSheet
			and shouldCloseShieldWithSideSheet(nil) -- inferred equivalent call
			and closePeoplePageWhenNoRoomBesideSideSheet(RobloxGui.AbsoluteSize.X)
		then
			return
		end

		if
			FFlagKeepSideSheetOpenBesideMenu
			and flag
			and getSideSheetVisibility()
			and hub.Visible
			and not getHasRoomForPeoplePage(false, RobloxGui.AbsoluteSize.X)
			and not doesMenuPageCloseSideSheet(getCurrentPageName()) -- inferred equivalent call
			and not shouldCloseShieldWithSideSheet(nil) -- inferred equivalent call
		then
			setIsMenuShownBesideSideSheet(false)
			toggleSideSheet(false)
			logSidesheetClosed(Source.NoRoom)
			return
		end

		local function getBackBarVisible() -- 2 equivalent calls inferred from this helper
			if not ((not v2.FFlagMoveTraversalButtonToSideSheet or hub.BackBarRef) and hub.BackBarRef:getValue()) then
				return false
			end
			return hub.BackBarRef:getValue().Visible
		end

		local function getFrontBarVisible() -- 2 equivalent calls inferred from this helper
			if not hub.FrontBarRef:getValue() then
				return false
			end
			return hub.FrontBarRef:getValue().Visible
		end

		if hub.Visible then
			if not Utility:IsPortrait() and not Utility:IsSmallTouchScreen() or Theme.AlwaysShowBottomBar() then
				if not hub.BottomButtonFrameRoot then
					mountMenuButtons()
				end
				if hub.PlayersPage then
					hub.PlayersPage:UnmountMenuButtonsContainer()
				end
			else
				if hub.BottomButtonFrameRoot then
					unmountMenuButtons() -- inferred equivalent call
				end
				if hub.PlayersPage then
					hub.PlayersPage:CreateMenuButtonsContainer()
				end
			end
		end

		local guiObject = Theme.MenuContainerPosition(hub.SettingsUIDelegate)
		local pageMaxHeight = InGameMenu.PageMaxHeight

		local v3
		if v2.isInExperienceUIVREnabled then
			v3 = hub.SettingsUIDelegate:getFullScreenSize()
		else
			v3 = RobloxGui.AbsoluteSize.y
		end

		local yOffset = 0.050000000000000044 * v3
		local isPortrait = Utility:IsPortrait()

		if v then
			pageMaxHeight = 800
			yOffset = 0.07 * v3
		elseif Utility:IsSmallTouchScreen() then
			yOffset = math.min(10, 0.010000000000000009 * v3)
		elseif v2.isInExperienceUIVREnabled and VRService.VREnabled then
			yOffset = 0
		end

		local position, anchorPoint, size

		if FFlagKeepSideSheetOpenBesideMenu then
			position, anchorPoint, size = applySharedMenuContainer(guiObject)
		else
			position, anchorPoint = applySideSheetLayoutToMenuContainer(guiObject.Position, guiObject.AnchorPoint) -- inferred equivalent call
			size = guiObject.Size
		end
		hub.MenuContainer.Size = size
		hub.MenuContainer.Position = position
		hub.MenuContainer.AnchorPoint = anchorPoint

		local offset = hub.HubBar.Size.Y.Offset
		local _ = yOffset * 2 + offset * 2

		local offset2 = 0
		if not v2.FFlagAddTraversalBackButton then
			if getBackBarVisible() and hub.BackBarRef:getValue() then -- inferred equivalent call
				offset2 = hub.BackBarRef:getValue().Size.Y.Offset
			end

			if v2.EngineFeatureTeleportHistoryButtons and getFrontBarVisible() and hub.FrontBarRef:getValue() then -- inferred equivalent call
				offset2 += hub.FrontBarRef:getValue().Size.Y.Offset
			end
		end

		if isPortrait then
			hub.HubBar.Position = UDim2.new(0.5, 0, 0, 10)
			hub.HubBar.Size = UDim2.new(0, constrainMenuWidthForSideSheet(RobloxGui.AbsoluteSize.X - 40), 0, 54) -- inferred equivalent call
		elseif v then
			hub.HubBar.Size = UDim2.new(0, 1200, 0, 100)
		elseif Utility:IsSmallTouchScreen() then
			hub.HubBar.Size = UDim2.new(0, constrainMenuWidthForSideSheet(RobloxGui.AbsoluteSize.X - 60), 0, 52) -- inferred equivalent call
		elseif v2.isInExperienceUIVREnabled then
			hub.HubBar.Size = UDim2.new(
				0,
				constrainMenuWidthForSideSheet(hub.SettingsUIDelegate:getHubBarSize()), -- inferred equivalent call
				0,
				60
			)
		else
			hub.HubBar.Size = UDim2.new(
				0,
				constrainMenuWidthForSideSheet(InGameMenu.HubBarWidth), -- inferred equivalent call
				0,
				InGameMenu.HubBarHeight
			)
		end

		local v4
		if isSideSheetEnabled or not Theme.AlwaysShowBottomBar() then
			v4 = hub.HubBar.Size.Y.Offset
		else
			v4 = hub.HubBar.Size.Y.Offset + hub.BottomButtonFrame.Size.Y.Offset
		end

		local v5 = yOffset * 2
			+ (
				(not v2.FFlagFixDisableTopPaddingError or hub.Pages.CurrentPage ~= nil)
				and hub.Pages.CurrentPage.DisableTopPadding
				and 0
				or v4
			)
		if not v2.FFlagAddTraversalBackButton then
			if getBackBarVisible() and hub.BackBarRef:getValue() then -- inferred equivalent call
				offset2 = hub.BackBarRef:getValue().Size.Y.Offset
			else
				offset2 = 0
			end
			if v2.EngineFeatureTeleportHistoryButtons and getFrontBarVisible() and hub.FrontBarRef:getValue() then -- inferred equivalent call
				offset2 += hub.FrontBarRef:getValue().Size.Y.Offset
			end
		end

		local besideSideSheetWindowArea
		if FFlagKeepSideSheetOpenBesideMenu and shouldInsetMenuForSideSheet() then
			besideSideSheetWindowArea = getBesideSideSheetWindowArea()
		end

		if besideSideSheetWindowArea then
			local menuContainerPadding = hub.MenuContainerPadding
			hub.HubBar.Size = UDim2.new(
				0,
				math.max(
					0,
					besideSideSheetWindowArea.size.X - menuContainerPadding.PaddingLeft.Offset
						- menuContainerPadding.PaddingRight.Offset
				),
				0,
				hub.HubBar.Size.Y.Offset
			)
			v4 = hub.HubBar.Size.Y.Offset
		end

		RunService.Heartbeat:wait()

		if shouldShowBottomBar(nil) then -- inferred equivalent call
			setBottomBarBindings() -- inferred equivalent call
			setBottomBarSelection(hub.Pages.CurrentPage)
		else
			removeBottomBarBindings()
		end

		if v2.isInExperienceUIVREnabled then
			v5 += hub.SettingsUIDelegate:getMenuContainerExtraSpace()
		end

		local v6 = v3 - v5 - offset2

		if if FFlagKeepSideSheetOpenBesideMenu then shouldInsetMenuForSideSheet() else shouldCloseShieldWithSideSheet(nil) then -- inferred equivalent call
			v6 = getSideSheetMenuPageHeight(
				hub.Shield.AbsoluteSize.Y,
				getSideSheetMenuReservedHeight(v4, offset2) -- inferred equivalent call
			)
		end

		if FFlagSideSheetOpenPeoplePage or FFlagKeepSideSheetOpenBesideMenu then
			local v7
			if FFlagKeepSideSheetOpenBesideMenu then
				v7 = shouldInsetMenuForSideSheet()
			else
				v7 = shouldCloseShieldWithSideSheet(nil) -- inferred equivalent call
			end

			hub.PageView.VerticalScrollBarInset =
				if v7 then Enum.ScrollBarInset.Always else Enum.ScrollBarInset.ScrollBar
		end

		local yOffset2

		if isPortrait then
			yOffset2 = v6
		elseif pageMaxHeight < v6 then
			yOffset2 = pageMaxHeight
			hub.HubBar.Position = UDim2.new(
				hub.HubBar.Position.X.Scale,
				hub.HubBar.Position.X.Offset,
				0.5,
				-pageMaxHeight / 2 - hub.HubBar.Size.Y.Offset
			)
			if hub.BottomButtonFrame then
				hub.BottomButtonFrame.Position = UDim2.new(
					hub.BottomButtonFrame.Position.X.Scale,
					hub.BottomButtonFrame.Position.X.Offset,
					0.5,
					pageMaxHeight / 2
				)
			end
		elseif v6 < 150 then
			yOffset2 = 150
			hub.HubBar.Position = UDim2.new(
				hub.HubBar.Position.X.Scale,
				hub.HubBar.Position.X.Offset,
				0.5,
				-75 - hub.HubBar.Size.Y.Offset
			)
			if hub.BottomButtonFrame then
				hub.BottomButtonFrame.Position = UDim2.new(
					hub.BottomButtonFrame.Position.X.Scale,
					hub.BottomButtonFrame.Position.X.Offset,
					0.5,
					75
				)
			end
		else
			yOffset2 = v6
			hub.HubBar.Position = UDim2.new(
				hub.HubBar.Position.X.Scale,
				hub.HubBar.Position.X.Offset,
				0,
				yOffset
			)
			if hub.BottomButtonFrame then
				hub.BottomButtonFrame.Position = UDim2.new(
					hub.BottomButtonFrame.Position.X.Scale,
					hub.BottomButtonFrame.Position.X.Offset,
					1,
					-(yOffset + v4)
				)
			end
		end

		if besideSideSheetWindowArea then
			local menuContainerPadding = hub.MenuContainerPadding
			yOffset2 = math.max(
				150,
				besideSideSheetWindowArea.size.Y - v4 - menuContainerPadding.PaddingTop.Offset
					- menuContainerPadding.PaddingBottom.Offset - offset2
			)
		end

		local udim = UDim2.fromOffset(hub.HubBar.AbsoluteSize.X, yOffset2)

		if hub.BottomButtonFrame then
			hub.BottomButtonFrame.Size = UDim2.new(0, hub.HubBar.Size.X.Offset, 0, hub.HubBar.Size.Y.Offset)
		end

		local hubPadding = Theme.HubPadding()
		local sum = hubPadding.PaddingLeft.Offset + hubPadding.PaddingRight.Offset
		local sum2 = hubPadding.PaddingTop.Offset + hubPadding.PaddingBottom.Offset
		hub.ReactPage.Size = UDim2.new(0, hub.HubBar.AbsoluteSize.X + sum, 0, yOffset2 + v4 + sum2)
		if besideSideSheetWindowArea then
			hub.ReactPage.Size = UDim2.fromOffset(besideSideSheetWindowArea.size.X, besideSideSheetWindowArea.size.Y)
		end

		hub.PageViewClipper.Size = udim
		if isPortrait then
			hub.PageViewClipper.Position = UDim2.new(
				0.5,
				0,
				0,
				hub.HubBar.Position.Y.Offset + hub.HubBar.AbsoluteSize.Y
			)
		else
			hub.PageViewClipper.Position = UDim2.new(
				hub.PageViewClipper.Position.X.Scale,
				hub.PageViewClipper.Position.X.Offset,
				0.5,
				-yOffset2 / 2
			)
		end
	end

	if FFlagSideSheetOpenPeoplePage or FFlagKeepSideSheetOpenBesideMenu then
		local function scheduleSideSheetPeoplePageLayoutRefresh()
			local currentPageName = getCurrentPageName() -- inferred equivalent call
			local doesMenuPageCloseSideSheet2 = doesMenuPageCloseSideSheet(currentPageName)
			if
				not doesMenuPageCloseSideSheet2
				and not getSideSheetVisibility()
				and (
					isSideSheetPairedWithPeoplePage() and getIsPeoplePageOpen() -- inferred equivalent call
					or FFlagKeepSideSheetOpenBesideMenu and getIsMenuShownBesideSideSheet(false)
				)
			then
				return
			end

			local v
			if FFlagKeepSideSheetOpenBesideMenu then
				v = shouldInsetMenuForSideSheet()
			else
				v = shouldCloseShieldWithSideSheet(nil) -- inferred equivalent call
			end

			local selectionBehaviorLeft
			if v then
				selectionBehaviorLeft = Enum.SelectionBehavior.Escape
			else
				selectionBehaviorLeft = Enum.SelectionBehavior.Stop
			end
			if hub.Modal then
				hub.Modal.Visible = shouldShowSettingsHubModal() -- inferred equivalent call
			end
			if FFlagKeepSideSheetOpenBesideMenu then
				publishIsMenuShownBesideSideSheet() -- inferred equivalent call
			end
			if hub.Page then
				hub.Page.SelectionBehaviorLeft = selectionBehaviorLeft
			end
			if hub.PageViewClipper then
				hub.PageViewClipper.SelectionBehaviorLeft = selectionBehaviorLeft
			end
			if hub._sideSheetLayoutRefreshScheduled then
				return
			end

			hub._sideSheetLayoutRefreshScheduled = true
			task.defer(function()
				hub._sideSheetLayoutRefreshScheduled = false
				if hub.Visible and hub.MenuContainer then
					onScreenSizeChanged()
				end
			end)
		end

		hub._scheduleSideSheetLayoutRefresh = scheduleSideSheetPeoplePageLayoutRefresh
		hub._sideSheetLayoutEffectDispose = Signals.createEffect(function(p)
			getSideSheetVisibility(p)
			getSideSheetDrawerWidth(p)
			getIsPeoplePageOpen(p)
			getDidSideSheetOpenWithPeoplePage(p)
			scheduleSideSheetPeoplePageLayoutRefresh()
		end)
	end

	local function onPreferredTransparencyChanged() -- 3 equivalent calls inferred from this helper
		hub.MenuContainer.BackgroundTransparency = Theme.transparency("MenuContainer", 1)
			* GuiService.PreferredTransparency
	end

	local function toggleQuickProfilerFromHotkey(kind: string, userInputState, _)
		if
			not UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
			and not UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
		then
			return
		end

		if kind == "Show Quick Profiler" and userInputState and userInputState == Enum.UserInputState.Begin then
			gameSettings.PerformanceStatsVisible = not gameSettings.PerformanceStatsVisible
		end
	end

	local function toggleDevConsole(kind: string, userInputState, _)
		if kind == "Open Dev Console" and userInputState and userInputState == Enum.UserInputState.Begin then
			DevConsoleMaster:ToggleVisibility()
		end
	end

	local v3 = isEnabled

	local dict = {
		[Enum.UserInputType.Gamepad1] = true,
		[Enum.UserInputType.Gamepad2] = true,
		[Enum.UserInputType.Gamepad3] = true,
		[Enum.UserInputType.Gamepad4] = true,
		[Enum.KeyCode.Left] = true,
		[Enum.KeyCode.Right] = true,
		[Enum.KeyCode.Up] = true,
		[Enum.KeyCode.Down] = true,
		[Enum.KeyCode.Tab] = true,
		[Enum.UserInputType.Touch] = false,
		[Enum.UserInputType.MouseButton1] = false,
		[Enum.UserInputType.MouseButton2] = false,
	}

	UserInputService.InputBegan:connect(function(input)
		if input.UserInputType and dict[input.UserInputType] ~= nil then
			v3 = dict[input.UserInputType]
		elseif input.KeyCode and dict[input.KeyCode] then
			v3 = dict[input.KeyCode]
		end
	end)
	UserInputService.InputChanged:connect(function(input)
		if input.KeyCode == Enum.KeyCode.Thumbstick1 or input.KeyCode == Enum.KeyCode.Thumbstick2 then
			if input.Position.magnitude >= 0.25 then
				v3 = true
			end
		elseif
			input.UserInputType == Enum.UserInputType.Touch
			or input.UserInputType == Enum.UserInputType.MouseMovement
		then
			v3 = false
		end
	end)

	local GetHeaderPosition

	local function fn(p, flag)
		if v2.FFlagInExperienceReportClosingBugfix and not hub.HubBar.Visible then
			return
		end
		local headerPosition = GetHeaderPosition(hub.Pages.CurrentPage)
		if headerPosition < 0 then return end

		local v = headerPosition + p
		if flag then
			if v > #hub.TabHeaders then
				v = 1
			elseif v < 1 then
				v = #hub.TabHeaders
			end
		end
		local tabHeader = hub.TabHeaders[v]

		if tabHeader then
			for k, _ in pairs(hub.Pages.PageTable) do
				if k:GetTabHeader() == tabHeader then
					hub:SwitchToPage(k, true, p)
					return
				end
			end
		end
	end

	local function fn2(_, userInputState, input)
		if userInputState ~= Enum.UserInputState.Begin then return end

		local v = 0
		if input.KeyCode == Enum.KeyCode.ButtonR1 then
			v = 1
		elseif input.KeyCode == Enum.KeyCode.ButtonL1 then
			v = -1
		end

		fn(v, true)
	end

	local function onInputBegan(input)
		if input.KeyCode == Enum.KeyCode.Tab then
			local sign
			if
				UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
				or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
			then
				sign = -1
			else
				sign = 1
			end

			fn(sign, true)
		end
	end

	local function fn3(_, userInputState, input)
		if userInputState ~= Enum.UserInputState.Begin then return end

		local v = 0
		if input.KeyCode == Enum.KeyCode.PageUp then
			v = -100
		elseif input.KeyCode == Enum.KeyCode.PageDown then
			v = 100
		end

		hub:ScrollPixels(v)
	end

	if v2.isInExperienceUIVREnabled or v2.FFlagEnableSettingsHubUIDelegateRollout then
		local SettingsUIDelegate = require(RobloxGui.Modules.Settings.SettingsUIDelegate)
		hub.SettingsUIDelegate = SettingsUIDelegate.new(hub)
	end
	createGui()

	if defineFastFlag then
		setupVoiceListeners()
	end

	function GetHeaderPosition(currentPage)
		local tabHeader = currentPage:GetTabHeader()
		if not tabHeader then return -1 end

		for k, tabHeader2 in pairs(hub.TabHeaders) do
			if tabHeader2 == tabHeader then
				return k
			end
		end

		return -1
	end

	local function fn4(zIndex, guiObject)
		if guiObject:IsA("GuiObject") then
			guiObject.ZIndex = zIndex
			local children = guiObject:GetChildren()
			for i = 1, #children do
				fn4(zIndex, children[i])
			end
		end
	end

	local function AddHeader(tabHeader, object)
		if not tabHeader then return end

		table.insert(hub.TabHeaders, tabHeader)
		object.TabPosition = #hub.TabHeaders

		local xScale = 1 / #hub.TabHeaders
		for i = 1, #hub.TabHeaders do
			local tabHeader2 = hub.TabHeaders[i]
			tabHeader2.Size = UDim2.new(xScale, 0, 1, 0)
		end

		fn4(3, tabHeader)
		tabHeader.Parent = hub.HubBarContainer
	end

	local function RemoveHeader(tabHeader)
		local foundIndex

		for i = 1, #hub.TabHeaders do
			if hub.TabHeaders[i] == tabHeader then
				foundIndex = i
				table.remove(hub.TabHeaders, i)
				break
			end
		end

		if foundIndex then
			for i = foundIndex, #hub.TabHeaders do
				local tabHeader2 = hub.TabHeaders[i]
				tabHeader2.Position = UDim2.new(
					tabHeader2.Position.X.Scale,
					tabHeader2.Position.X.Offset - tabHeader.AbsoluteSize.X,
					tabHeader2.Position.Y.Scale,
					tabHeader2.Position.Y.Offset
				)
			end
		end

		tabHeader.Parent = nil
	end

	function hub:AddPage(object)
		hub.Pages.PageTable[object] = true
		AddHeader(object:GetTabHeader(), object)
		object.Page.Position = UDim2.new(object.TabPosition - 1, 0, 0, 0)
		object.LastSelectableObjectsUpdated:connect(function()
			setBottomBarSelection(object)
		end)
		if v2.FFlagIEMTabFocusNav then
			setTabHeaderSelection(object) -- inferred equivalent call
			updateTabHeaderWrapping() -- inferred equivalent call
			object.FirstSelectableObjectsUpdated:connect(function()
				setTabHeaderSelection(object) -- inferred equivalent call
			end)
		end
	end

	function hub:RemovePage(object)
		hub.Pages.PageTable[object] = nil
		RemoveHeader(object:GetTabHeader())
		object.LastSelectableObjectsUpdated:disconnect()
		if v2.FFlagIEMTabFocusNav then
			object.FirstSelectableObjectsUpdated:disconnect()
			updateTabHeaderWrapping() -- inferred equivalent call
		end
	end

	function hub:HideBar()
		hub.HubBar.Visible = false
		hub.PageViewClipper.Visible = false
		if hub.BottomButtonFrame then
			removeBottomBarBindings()
		end
	end

	function hub:ShowBar()
		hub.HubBar.Visible = true
		hub.PageViewClipper.Visible = true
		if hub.BottomButtonFrame and shouldShowBottomBar(nil) then -- inferred equivalent call
			setBottomBarBindings() -- inferred equivalent call
			setBottomBarSelection(hub.Pages.CurrentPage)
		end
	end

	function hub:ScrollPixels(p)
		local y = hub.PageView.CanvasPosition.Y
		local y2 = hub.PageView.CanvasSize.Y.Offset - hub.PageViewClipper.AbsoluteSize.y
		local y3 = math.max(0, math.min(y + p, y2))
		hub.PageView.CanvasPosition = Vector2.new(0, y3)
	end

	function hub:ScrollToFrame(guiObject, flag)
		if v3 or flag then
			local dy = guiObject.AbsolutePosition.y - hub.Pages.CurrentPage.Page.AbsolutePosition.y
			local y = dy + guiObject.AbsoluteSize.y

			if dy < hub.PageView.CanvasPosition.y then
				hub.PageView.CanvasPosition = Vector2.new(0, dy)
			elseif
				hub.Pages.CurrentPage.Page.Name == Constants.PeoplePageKey
				and y - hub.PageView.CanvasPosition.y > hub.PageView.AbsoluteSize.Y - Constants.PeoplePageScrollBuffer
			then
				hub.PageView.CanvasPosition = Vector2.new(
					0,
					y - hub.PageView.AbsoluteSize.Y + Constants.PeoplePageScrollBuffer
				)
			elseif y - hub.PageView.CanvasPosition.y > hub.PageViewClipper.Size.Y.Offset then
				hub.PageView.CanvasPosition = Vector2.new(0, y - hub.PageViewClipper.Size.Y.Offset)
			end
		end
	end

	function hub:GetFirstPageWithTabHeader()
		local foundKey
		for k, _ in pairs(hub.Pages.PageTable) do
			local tabHeader = k:GetTabHeader()
			if tabHeader ~= nil and k.TabPosition == 1 then
				foundKey = k
				break
			end
		end

		if foundKey == nil then
			error("No page with tab header found")
			return nil
		end

		return foundKey
	end

	function hub:InitInPage(currentPage)
		local tabPosition = currentPage.TabPosition
		for k, _ in pairs(hub.Pages.PageTable) do
			if k ~= currentPage then
				k:Hide(-1, tabPosition, true, nil, hub.PageViewInnerFrame)
			end
		end

		if Utility:IsSmallTouchScreen() and hub.BottomButtonFrame then
			if shouldShowBottomBar(currentPage) then -- inferred equivalent call
				setBottomBarBindings() -- inferred equivalent call
				setBottomBarSelection(currentPage)
			else
				hub.BottomButtonFrame.Visible = false
			end

			hub.HubBar.Visible = shouldShowHubBar(currentPage) -- inferred equivalent call
		end

		local isPageClipped = currentPage.IsPageClipped == true
		hub.PageViewClipper.ClipsDescendants = isPageClipped
		hub.PageView.ClipsDescendants = isPageClipped

		hub.PageViewInnerFrame.ClipsDescendants = isPageClipped

		hub.Pages.CurrentPage = currentPage
		hub.Pages.CurrentPage.Active = true
		hub.CurrentPageSignal:fire(hub.Pages.CurrentPage and hub.Pages.CurrentPage.Page.Name or nil)
		if FFlagKeepSideSheetOpenBesideMenu and hub._scheduleSideSheetLayoutRefresh then
			hub._scheduleSideSheetLayoutRefresh()
		end

		if isSideSheetEnabled then
			updatePageTitleHeader(hub.Pages.CurrentPage) -- inferred equivalent call
		end

		local size = hub.Pages.CurrentPage:GetSize()
		hub.PageView.CanvasSize = UDim2.new(0, 0, 0, size.Y)

		changedConnection = hub.Pages.CurrentPage.Page.Changed:connect(function(kind)
			if kind == "AbsoluteSize" then
				local size = hub.Pages.CurrentPage:GetSize()
				hub.PageView.CanvasSize = UDim2.new(0, 0, 0, size.Y)
			end
		end)
	end

	function hub:SwitchToPage(currentPage, flag, p, p2, _, p3)
		if hub.Pages.PageTable[currentPage] == nil then return end

		if v2.FFlagPreventHiddenSwitchPage and hub:GetVisibility() == false then
			return
		end

		if defineFastFlag2 then
			if currentPage.Page.Name == "ReportAbuseMenuNewContainerPage" then
				hub.PageViewInnerFrame.UIPadding.PaddingTop = UDim.new(0, 0)
			else
				hub.PageViewInnerFrame.UIPadding.PaddingTop = UDim.new(0, 5)
			end
		end

		local udim = UDim.new(0, 0)
		local udim_3 = UDim.new(0, 0)
		local v = not (Utility:IsPortrait() or Utility:IsSmallTouchScreen()) or Theme.AlwaysShowBottomBar()
		if not Utility:IsSmallTouchScreen() then
			v = true
		end

		if hub.HubBar and not shouldShowHubBar(currentPage) and not currentPage.DisableTopPadding then -- inferred equivalent call
			udim = UDim.new(0, hub.HubBar.AbsoluteSize.Y)
		end

		if not isSideSheetEnabled and hub.BottomButtonFrame and v and not shouldShowBottomBar(currentPage) then -- inferred equivalent call
			udim_3 = UDim.new(0, hub.BottomButtonFrame.AbsoluteSize.Y)
		end

		local hubPadding = Theme.HubPadding()
		hub.MenuContainerPadding.PaddingLeft = hubPadding.PaddingLeft
		hub.MenuContainerPadding.PaddingRight = hubPadding.PaddingRight
		hub.MenuContainerPadding.PaddingBottom = hubPadding.PaddingBottom + udim_3
		hub.MenuContainerPadding.PaddingTop = hubPadding.PaddingTop + udim

		local guiObject = Theme.MenuContainerPosition(hub.SettingsUIDelegate)
		local position, anchorPoint, size

		if FFlagKeepSideSheetOpenBesideMenu then
			position, anchorPoint, size = applySharedMenuContainer(guiObject)
		else
			position, anchorPoint = applySideSheetLayoutToMenuContainer(guiObject.Position, guiObject.AnchorPoint) -- inferred equivalent call
			size = guiObject.Size
		end
		hub.MenuContainer.Position = position
		hub.MenuContainer.Size = size
		hub.MenuContainer.AnchorPoint = anchorPoint

		if
			p == nil
			and hub.Pages.CurrentPage
			and hub.Pages.CurrentPage.TabHeader
			and currentPage
			and currentPage.TabHeader
		then
			if hub.Pages.CurrentPage.TabHeader.AbsolutePosition.x < currentPage.TabHeader.AbsolutePosition.x then
				p = 1
			else
				p = -1
			end
		end

		if p == nil then
			p = 1
		end

		if FFlagKeepSideSheetOpenBesideMenu and isSideSheetEnabled and shouldInsetMenuForSideSheet() then
			p2 = true
		end

		if hub.Pages.CurrentPage and changedConnection ~= nil then
			changedConnection:disconnect()
			hub.Pages.CurrentPage.Active = false
		end

		if v2.FFlagFixDisabledScrollOnIos and canvasPositionChangedConnection ~= nil then
			canvasPositionChangedConnection:Disconnect()
			canvasPositionChangedConnection = nil
		end

		local tabPosition = currentPage.TabPosition
		for currentPage2, _ in pairs(hub.Pages.PageTable) do
			if currentPage2 ~= currentPage then
				currentPage2:Hide(
					-p,
					tabPosition,
					p2,
					nil,
					hub.PageViewInnerFrame,
					currentPage2 == hub.Pages.CurrentPage
				)
			end
		end

		if hub.BottomButtonFrame then
			if shouldShowBottomBar(currentPage) then -- inferred equivalent call
				setBottomBarBindings() -- inferred equivalent call
				setBottomBarSelection(currentPage)
			else
				hub.BottomButtonFrame.Visible = false
			end

			hub.HubBar.Visible = shouldShowHubBar(currentPage) -- inferred equivalent call
		end
		if v2.FFlagIEMTabFocusNav then
			setTabHeaderSelection(currentPage) -- inferred equivalent call
		end

		local isPageClipped = currentPage.IsPageClipped == true
		hub.PageViewClipper.ClipsDescendants = isPageClipped
		hub.PageView.ClipsDescendants = isPageClipped
		hub.PageViewInnerFrame.ClipsDescendants = isPageClipped

		hub.Pages.CurrentPage = currentPage
		hub.Pages.CurrentPage:Display(hub.PageViewInnerFrame, p2)
		hub.Pages.CurrentPage.Active = true
		hub.CurrentPageSignal:fire(hub.Pages.CurrentPage and hub.Pages.CurrentPage.Page.Name or nil)
		if FFlagKeepSideSheetOpenBesideMenu and hub._scheduleSideSheetLayoutRefresh then
			hub._scheduleSideSheetLayoutRefresh()
		end

		if isSideSheetEnabled then
			updatePageTitleHeader(hub.Pages.CurrentPage) -- inferred equivalent call
		end

		if shouldDisableDefaultScroll(nil) then -- inferred equivalent call
			hub.PageView.ScrollBarThickness = 0
			hub.PageView.ScrollingEnabled = false
			hub.PageView.CanvasPosition = Vector2.new(0, 0)
			hub.PageView.CanvasSize = UDim2.new(1, 0, 1, 0)

			if v2.FFlagFixDisabledScrollOnIos then
				canvasPositionChangedConnection = hub.PageView
					:GetPropertyChangedSignal("CanvasPosition")
					:Connect(function()
						if hub.PageView.CanvasPosition.Magnitude > 0 then
							hub.PageView.CanvasPosition = Vector2.new(0, 0)
						end
					end)
			end
		else
			hub.PageView.ScrollBarThickness = Theme.DefaultScrollBarThickness
			hub.PageView.ScrollingEnabled = true
			local currentPageSize = hub.Pages.CurrentPage:GetSize()
			hub.PageView.CanvasSize = UDim2.new(0, 0, 0, currentPageSize.Y)
		end

		changedConnection = hub.Pages.CurrentPage.Page.Changed:connect(function(kind)
			if kind == "AbsoluteSize" and not shouldDisableDefaultScroll(nil) then -- inferred equivalent call
				local size = hub.Pages.CurrentPage:GetSize()
				hub.PageView.CanvasSize = UDim2.new(0, 0, 0, size.Y)
			end
		end)

		if hub.MenuStack[#hub.MenuStack] ~= hub.Pages.CurrentPage and not flag then
			hub.MenuStack[#hub.MenuStack + 1] = hub.Pages.CurrentPage
		end

		if currentPage.DisableTopPadding then
			onScreenSizeChanged()
		end

		local v4 = ({})
		v4.universeid = tostring(game.GameId)
		if v2.GetFFlagReportAbuseMenuEntrypointAnalytics() and p3 then
			v4 = Cryo.Dictionary.join(v4, p3)
		end

		if v2.FFlagRespawnChromeShortcutTelemetry and v4.used_shortcut == nil then
			v4.used_shortcut = false
		end

		if v4.playsessionid == nil then
			v4.playsessionid = hub.playSessionId
		end

		if currentPage then
			if v2.FFlagHelpPageIXPExposure and hub.HelpPage == currentPage and not hub.HelpPageIXPFetched then
				IXPServiceWrapper:LogUserLayerExposure(v2.FStringHelpPageIXPLayer)
				hub.HelpPageIXPFetched = true
			end

			if hub.GameSettingsPage == currentPage then
				RbxAnalyticsService:SetRBXEventStream(
					Constants.AnalyticsTargetName,
					"open_GameSettings_tab",
					Constants.AnalyticsMenuActionName,
					v4
				)
				if Flags.FFlagIEMSettingsLogExposureIXPFlags and not hub.GameSettingsPageReorderIXPFetched then
					IXPServiceWrapper:LogFlagLinkedUserLayerExposure(v2.GetFStringInExperienceMenuIXPLayer())
					hub.GameSettingsPageReorderIXPFetched = true
				end
			else
				RbxAnalyticsService:SetRBXEventStream(
					Constants.AnalyticsTargetName,
					"open_" .. currentPage.Page.Name .. "_tab",
					Constants.AnalyticsMenuActionName,
					v4
				)
			end
			ExperienceMenuSessionManagerInstance:MenuSwitchToPage(currentPage.Page)
		else
			RbxAnalyticsService:SetRBXEventStream(
				Constants.AnalyticsTargetName,
				"open_unknown_tab",
				Constants.AnalyticsMenuActionName,
				v4
			)
			ExperienceMenuSessionManagerInstance:CloseOpenedMenuTab()
		end

		if v2.FFlagAddTraversalHistory and v2.FFlagIntegrateTraversalHistoryInSideSheet then
			local reactPageSignal = ReactPageSignal(false)
			reactPageSignal.setCurrentReactPage(nil)
		end
	end

	function hub:SetActive(active)
		hub.Active = active

		if hub.Pages.CurrentPage then
			hub.Pages.CurrentPage.Active = active
		end
	end

	function clearMenuStack()
		while hub.MenuStack and #hub.MenuStack > 0 do
			hub:PopMenu()
		end
	end

	function setOverrideMouseIconBehavior()
		if not hub.Visible then
			return
		end

		if UserInputService:GetLastInputType() == Enum.UserInputType.Gamepad1 or VRService.VREnabled then
			MouseIconOverrideService.push(SettingsHubCursorOverride, Enum.OverrideMouseIconBehavior.ForceHide)
		else
			MouseIconOverrideService.push(SettingsHubCursorOverride, Enum.OverrideMouseIconBehavior.ForceShow)
		end
	end

	function checkLeaveGameUpsell()
		if not v2.GetFFlagEnableLeaveGameUpsellEntrypoint() then
			return
		end

		if not hub.sessionStartTime then
			hub.sessionStartTime = os.time()
		end
		if not hub.sessionStartTime then
			return
		end

		if not hub.checkedUpsell and hub.leaveGameUpsellProp == VoiceChatConstants.PHONE_UPSELL_VALUE_PROP.None then
			hub.checkedUpsell = true
			hub.leaveGameUpsellProp = default:FetchPhoneVerificationUpsell(
				VoiceChatConstants.EXIT_CONFIRMATION_PHONE_UPSELL_IXP_LAYER,
				hub.sessionStartTime,
				true
			)
			hub.LeaveGameUpsellPage:SetUpsellProp(hub.leaveGameUpsellProp)
			task.delay(duration, function()
				hub.checkedUpsell = false
			end)
		elseif hub.checkedUpsell then
			local leaveGameUpsellProp = default:FetchPhoneVerificationUpsell(
				VoiceChatConstants.EXIT_CONFIRMATION_PHONE_UPSELL_IXP_LAYER,
				hub.sessionStartTime,
				false
			)
			if hub.leaveGameUpsellProp ~= leaveGameUpsellProp then
				hub.leaveGameUpsellProp = leaveGameUpsellProp
				hub.LeaveGameUpsellPage:SetUpsellProp(hub.leaveGameUpsellProp)
			end
		end
	end
	local function getDarkenBackgroundGoalTransparency() -- 2 equivalent calls inferred from this helper
		if v2.isInExperienceUIVREnabled then
			return hub.SettingsUIDelegate:getDarkBackgroundTheme().Transparency
		end
		return (Theme.transparency("DarkenBackground"))
	end

	local function fadeDarkenBackgroundWithSideSheet(flag: boolean)
		local darkenBackground = hub.DarkenBackground
		if not darkenBackground then
			return
		end

		if hub.DarkenBackgroundTween then
			hub.DarkenBackgroundTween:Cancel()
		end
		hub._isFadingOutSideSheetDarkenBackground = not flag
		if flag then
			if not darkenBackground.Visible then
				darkenBackground.BackgroundTransparency = 1
			end
			darkenBackground.Visible = true
		end

		local tween = TweenService:Create(
			darkenBackground,
			TweenInfo.new(getSideSheetAnimationDuration(), Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{ BackgroundTransparency = if flag then getDarkenBackgroundGoalTransparency() else 1 } -- inferred equivalent call
		)
		hub.DarkenBackgroundTween = tween
		tween.Completed:Connect(function(playbackState)
			if playbackState == Enum.PlaybackState.Completed and hub.DarkenBackgroundTween == tween then
				hub.DarkenBackgroundTween = nil
				hub._isFadingOutSideSheetDarkenBackground = false
				if not flag and v2.FFlagSettingsHubIndependentBackgroundVisibility then
					darkenBackground.Visible = false
				end
			end
		end)
		tween:Play()
	end

	local fn5
	if v2.FFlagSettingsHubIndependentBackgroundVisibility then
		fn5 = function(visible, flag, p)
			if not hub.DarkenBackground then
				return
			end

			if FFlagKeepSideSheetOpenBesideMenu then
				if hub._isDarkenBackgroundHeldForSideSheet then
					return
				end
				if not visible and hub._isFadingOutSideSheetDarkenBackground then
					return
				end
				hub._isFadingOutSideSheetDarkenBackground = false
			end

			if
				not visible
				and hub.DarkenBackground.Visible
				and (InExperienceAppChatModal:getVisible() or hub.Visible)
			then
				return
			end

			local darkenBackgroundGoalTransparency = 1
			local easingStyle = Enum.EasingStyle.Quart

			local tweenTime = getShieldCloseTweenTime( -- inferred equivalent call
				if Constants then Constants.ShieldCloseAnimationTweenTime else 0.4,
				p
			)
			if visible then
				darkenBackgroundGoalTransparency = getDarkenBackgroundGoalTransparency() -- inferred equivalent call
				easingStyle = Enum.EasingStyle.Quad
				tweenTime = getShieldOpenTweenTime(if Constants then Constants.ShieldOpenAnimationTweenTime else 0.5) -- inferred equivalent call
			end

			if flag then
				if hub.DarkenBackgroundTween then
					hub.DarkenBackgroundTween:Cancel()
					hub.DarkenBackgroundTween = nil
				end
				hub.DarkenBackground.BackgroundTransparency = darkenBackgroundGoalTransparency
			else
				local tweenInfo = TweenInfo.new(
					tweenTime,
					easingStyle,
					Enum.EasingDirection.Out
				)
				if hub.DarkenBackgroundTween then
					hub.DarkenBackgroundTween:Cancel()
				end
				hub.DarkenBackgroundTween = TweenService:Create(hub.DarkenBackground, tweenInfo, {
					BackgroundTransparency = darkenBackgroundGoalTransparency,
				})
				hub.DarkenBackgroundTween:Play()
			end

			hub.DarkenBackground.Visible = visible
		end
	end
	function setVisibilityInternal(visible, p, currentPage, _, source)
		local result = shouldCloseShieldWithSideSheet(nil) -- inferred equivalent call
		local v = FFlagKeepSideSheetOpenBesideMenu and shouldInsetMenuForSideSheet()
		local keepSideSheetOpenForMenuReplacement = false
		local animateCloseWithSideSheet = false
		if FFlagKeepSideSheetOpenBesideMenu then
			keepSideSheetOpenForMenuReplacement = hub._keepSideSheetOpenForMenuReplacement == true
			hub._keepSideSheetOpenForMenuReplacement = false
			animateCloseWithSideSheet = hub._animateCloseWithSideSheet == true
			hub._animateCloseWithSideSheet = false
		end
		local sideSheetPairedWithPeoplePage = not visible
			and hub.Visible
			and not keepSideSheetOpenForMenuReplacement
			and not animateCloseWithSideSheet
			and (isSideSheetPairedWithPeoplePage() or v) -- inferred equivalent call
		local sideSheetCloseSource = if FFlagKeepSideSheetOpenBesideMenu then hub._sideSheetCloseSource else nil
		if FFlagKeepSideSheetOpenBesideMenu then
			hub._sideSheetCloseSource = nil
		end

		if sideSheetPairedWithPeoplePage then
			local sideSheetVisibility = FFlagKeepSideSheetOpenBesideMenu and getSideSheetVisibility()
			toggleSideSheet(false)
			if sideSheetVisibility then
				logSidesheetClosed(
					if sideSheetCloseSource ~= nil then sideSheetCloseSource else Source.MenuClosed
				)
			end
		end

		if FFlagKeepSideSheetOpenBesideMenu and (sideSheetPairedWithPeoplePage or animateCloseWithSideSheet) then
			result = true
		end

		local v4
		if v2.isInExperienceUIVREnabled then
			v4 = p or not hub.SettingsUIDelegate:isOpenCloseAnimationAllowed()
		else
			v4 = p
		end

		hub.OpenStateChangedCount += 1

		local flag4 = visible ~= hub.Visible
		hub.Visible = visible

		if v2.FFlagEnableInGameMenuDurationLogger and flag4 and not visible then
			PerfUtils.menuClose()
		end

		if hub.ResizedConnection then
			hub.ResizedConnection:disconnect()
			hub.ResizedConnection = nil
		end

		if hub.BackBarVisibleConnection then
			hub.BackBarVisibleConnection:disconnect()
			hub.BackBarVisibleConnection = nil
		end

		if v2.EngineFeatureTeleportHistoryButtons and hub.FrontBarVisibleConnection then
			hub.FrontBarVisibleConnection:disconnect()
			hub.FrontBarVisibleConnection = nil
		end

		if hub.PreferredTransparencyChangedConnection then
			hub.PreferredTransparencyChangedConnection:disconnect()
			hub.PreferredTransparencyChangedConnection = nil
		end

		hub.Modal.Visible = if FFlagSideSheetOpenPeoplePage or FFlagKeepSideSheetOpenBesideMenu
			then shouldShowSettingsHubModal() -- inferred equivalent call
			else hub.Visible
		if FFlagKeepSideSheetOpenBesideMenu then
			publishIsMenuShownBesideSideSheet() -- inferred equivalent call
		end

		if hub.TabConnection then
			hub.TabConnection:disconnect()
			hub.TabConnection = nil
		end

		local PlayerListManager = require(RobloxGui.Modules.PlayerList.PlayerListManager)

		if v2.FFlagSettingsHubIndependentBackgroundVisibility then
			fn5(hub.Visible, v4, result)
		end

		if hub.Visible then
			hub.ResizedConnection = RobloxGui.Changed:connect(function(kind)
				if kind == "AbsoluteSize" then
					onScreenSizeChanged(if FFlagKeepSideSheetOpenBesideMenu then true else nil)
				end
			end)

			if not Utility:IsSmallTouchScreen() then
				mountMenuButtons()
			elseif hub.PlayersPage then
				hub.PlayersPage:CreateMenuButtonsContainer()
			end

			if not v2.FFlagAddTraversalBackButton then
				if (not v2.FFlagMoveTraversalButtonToSideSheet or hub.BackBarRef) and hub.BackBarRef:getValue() then
					hub.BackBarVisibleConnection = hub.BackBarRef
						:getValue()
						:GetPropertyChangedSignal("Visible")
						:connect(function()
							onScreenSizeChanged()
						end)
				end
				if v2.EngineFeatureTeleportHistoryButtons and hub.FrontBarRef:getValue() then
					hub.FrontBarVisibleConnection = hub.FrontBarRef
						:getValue()
						:GetPropertyChangedSignal("Visible")
						:connect(function()
							onScreenSizeChanged()
						end)
				end
			end
			onScreenSizeChanged()

			hub.PreferredTransparencyChangedConnection = GuiService:GetPropertyChangedSignal("PreferredTransparency")
				:connect(function()
					onPreferredTransparencyChanged() -- inferred equivalent call
				end)
			onPreferredTransparencyChanged() -- inferred equivalent call

			hub.SettingsShowSignal:fire(hub.Visible)

			GuiService:SetMenuIsOpen(true, "SettingsHub")
			ExperienceMenuSessionManagerInstance:OpenExperienceMenu()
			hub.Shield.Visible = hub.Visible
			GuiService:CloseInspectMenu()

			if v4 or not hub.Shield:IsDescendantOf(game) then
				hub.Shield.Position = UDim2.new(0, 0, 0, 0)
				if not v2.FFlagSettingsHubIndependentBackgroundVisibility and hub.DarkenBackground then
					if hub.DarkenBackgroundTween then
						hub.DarkenBackgroundTween:Cancel()
						hub.DarkenBackgroundTween = nil
					end
					hub.DarkenBackground.BackgroundTransparency = Theme.transparency("DarkenBackground")
				end
			else
				local shieldOpenTweenTime = getShieldOpenTweenTime(if Constants then Constants.ShieldOpenAnimationTweenTime else 0.5) -- inferred equivalent call
				if gameSettings.ReducedMotion then
					if hub.ReducedMotionOpenTween then
						hub.ReducedMotionOpenTween:Cancel()
						hub.ReducedMotionOpenTween = nil
					end
					if hub.ReducedMotionCloseTween then
						hub.ReducedMotionCloseTween:Cancel()
						hub.ReducedMotionCloseTween = nil
					end

					hub.Shield.Parent = hub.CanvasGroup
					hub.CanvasGroup.GroupTransparency = 1
					hub.CanvasGroup.Visible = true
					hub.Shield.Position = UDim2.new(0, 0, 0, 0)

					local tweenInfo = TweenInfo.new(0.25)
					local goal = { GroupTransparency = 0 }
					hub.ReducedMotionOpenTween = TweenService:Create(hub.CanvasGroup, tweenInfo, goal)
					hub.ReducedMotionOpenTween:Play()

					hub.ReducedMotionOpenTween.Completed:Connect(function(playbackState)
						if playbackState == Enum.PlaybackState.Completed then
							hub.Shield.Parent = hub.ClippingShield
							hub.ReducedMotionOpenTween = nil
						end

						hub.CanvasGroup.Visible = false
					end)

					if v2.FFlagEnableInGameMenuDurationLogger then
						PerfUtils.menuOpenComplete()
					end
				else
					hub.Shield:TweenPositionInternal(
						UDim2.new(0, 0, 0, 0),
						Enum.EasingDirection.InOut,
						Enum.EasingStyle.Quart,
						shieldOpenTweenTime,
						true,
						function()
							if v2.FFlagEnableInGameMenuDurationLogger then
								PerfUtils.menuOpenComplete()
							end
						end
					)
				end

				if not v2.FFlagSettingsHubIndependentBackgroundVisibility and hub.DarkenBackground then
					local tweenInfo = TweenInfo.new(
						shieldOpenTweenTime,
						Enum.EasingStyle.Quad,
						Enum.EasingDirection.Out
					)
					if hub.DarkenBackgroundTween then
						hub.DarkenBackgroundTween:Cancel()
					end
					hub.DarkenBackgroundTween = TweenService:Create(hub.DarkenBackground, tweenInfo, {
						BackgroundTransparency = Theme.transparency("DarkenBackground"),
					})
					hub.DarkenBackgroundTween:Play()
				end
			end

			local function fn6() end
			if v2.isInExperienceUIVREnabled then
				fn6 = function(p, p2, p3)
					if hub.SettingsUIDelegate:isInputEventNeededBySettings(p, p2, p3) then
						return Enum.ContextActionResult.Pass
					end
					return nil
				end
			end
			ContextActionService:BindCoreAction(
				"RbxSettingsHubStopCharacter",
				fn6,
				false,
				Enum.PlayerActions.CharacterForward,
				Enum.PlayerActions.CharacterBackward,
				Enum.PlayerActions.CharacterLeft,
				Enum.PlayerActions.CharacterRight,
				Enum.PlayerActions.CharacterJump,
				Enum.KeyCode.LeftShift,
				Enum.KeyCode.RightShift,
				Enum.KeyCode.Tab,
				Enum.UserInputType.Gamepad1,
				Enum.UserInputType.Gamepad2,
				Enum.UserInputType.Gamepad3,
				Enum.UserInputType.Gamepad4
			)

			if not isSideSheetEnabled then
				ContextActionService:BindCoreAction(
					"RbxSettingsHubSwitchTab",
					fn2,
					false,
					Enum.KeyCode.ButtonR1,
					Enum.KeyCode.ButtonL1
				)
			end
			ContextActionService:BindCoreAction(
				"RbxSettingsScrollHotkey",
				fn3,
				false,
				Enum.KeyCode.PageUp,
				Enum.KeyCode.PageDown
			)

			if shouldShowBottomBar(nil) then -- inferred equivalent call
				setBottomBarBindings() -- inferred equivalent call
				setBottomBarSelection(hub.Pages.CurrentPage)
			end

			if v2.ChromeEnabled and v2.FFlagEnableConsoleExpControls then
				local Service = require(RobloxGui.Modules.Chrome.Service)
				local UnibarConstants = require(RobloxGui.Modules.Chrome.ChromeShared.Unibar.Constants)
				Service:setShortcutBar(UnibarConstants.TILTMENU_SHORTCUTBAR_ID)
			end

			if not isSideSheetEnabled then
				hub.TabConnection = UserInputService.InputBegan:connect(onInputBegan)
			end

			setOverrideMouseIconBehavior()
			lastInputTypeChangedConnection = UserInputService.LastInputTypeChanged:connect(setOverrideMouseIconBehavior)
			if UserInputService.MouseEnabled and not VRService.VREnabled then
				MouseIconOverrideService.push(SettingsHubCursorOverride, Enum.OverrideMouseIconBehavior.ForceShow)
			end

			hub:CloseReactPage()

			if currentPage then
				removeBottomBarBindings()
				hub:SwitchToPage(currentPage, nil, 1, true)
			else
				hub:SwitchToPage(hub:GetFirstPageWithTabHeader(), nil, 1, true)
			end

			if
				not v2.isInExperienceUIVREnabled
				or v2.InExperienceUIVRIXP:isMovePanelToCenter()
				or not VRService.VREnabled
			then
				if PlayerListManager:GetIsModal() then
					PlayerListManager:SetVisibility(false)
				else
					PlayerListManager:HideTemp("SettingsMenu", true)
				end

				if
					not (
						v2.isInExperienceUIVREnabled
						and v2.InExperienceUIVRIXP:isMovePanelToCenter()
						and v2.FFlagSpatialUIFixMenuPanelChatExclusive
						and VRService.VREnabled
					)
				then
					ChatSelector:HideTemp("SettingsMenu", true)
				end

				if FFlagEnableNewBackpack then
					features.setVisibility(features.FeatureName.Backpack, false)
				else
					local BackpackScript = require(RobloxGui.Modules.BackpackScript)
					if BackpackScript.IsOpen then
						BackpackScript:OpenClose()
					end
				end
			end

			if v2.GetFFlagEnableAppChatInExperience() and InExperienceAppChatModal:getVisible() then
				flag = true
				InExperienceAppChatModal.default:setVisible(false)
			end

			if not v2.isInExperienceUIVREnabled then
				if FFlagEnableNewBackpack then
					features.setVisibility(features.FeatureName.Backpack, false)
				else
					local BackpackScript = require(RobloxGui.Modules.BackpackScript)
					if BackpackScript.IsOpen then
						BackpackScript:OpenClose()
					end
				end
			end

			hub.GameSettingsPage:OpenSettingsPage()
		else
			hub.CurrentPageSignal:fire("")
			unmountMenuButtons() -- inferred equivalent call

			if hub.PlayersPage then
				hub.PlayersPage:UnmountMenuButtonsContainer()
			end

			if v2.ChromeEnabled and v2.FFlagEnableConsoleExpControls then
				local Service = require(RobloxGui.Modules.Chrome.Service)
				Service:setShortcutBar(nil)
			end

			if v2.GetFFlagEnableAppChatInExperience() and flag then
				flag = false
			end

			if v2.isInExperienceUIVREnabled and v2.InExperienceUIVRIXP:isMovePanelToCenter() then
				PlayerListManager:HideTemp("SettingsMenu", false)

				if not v2.FFlagSpatialUIFixMenuPanelChatExclusive or not VRService.VREnabled then
					ChatSelector:HideTemp("SettingsMenu", false)
				end
			end

			if v4 then
				hub.Shield.Position = SHIELD_INACTIVE_POSITION
				hub.Shield.Visible = hub.Visible
				hub.SettingsShowSignal:fire(hub.Visible)
				GuiService:SetMenuIsOpen(false, "SettingsHub")
				ExperienceMenuSessionManagerInstance:CloseExperienceMenu()
				if v2.FFlagEnableInGameMenuDurationLogger then
					PerfUtils.menuCloseComplete()
				end

				if not v2.FFlagSettingsHubIndependentBackgroundVisibility and hub.DarkenBackground then
					if hub.DarkenBackgroundTween then
						hub.DarkenBackgroundTween:Cancel()
						hub.DarkenBackgroundTween = nil
					end
					hub.DarkenBackground.BackgroundTransparency = 1
				end
			else
				local shieldCloseTweenTime = getShieldCloseTweenTime( -- inferred equivalent call
					if Constants then Constants.ShieldCloseAnimationTweenTime else 0.4,
					result
				)
				local function handleShieldClose()
					if not v2.FFlagAddTraversalBackButton then
						hub.SettingsShowSignal:fire(hub.Visible)
					end
					if not hub.Visible then
						GuiService:SetMenuIsOpen(false, "SettingsHub")
						ExperienceMenuSessionManagerInstance:CloseExperienceMenu()
					end
					if v2.FFlagEnableInGameMenuDurationLogger then
						PerfUtils.menuCloseComplete()
					end
				end

				if v2.FFlagAddTraversalBackButton then
					hub.SettingsShowSignal:fire(hub.Visible)
				end

				if gameSettings.ReducedMotion then
					if hub.ReducedMotionOpenTween then
						hub.ReducedMotionOpenTween:Cancel()
						hub.ReducedMotionOpenTween = nil
					end
					if hub.ReducedMotionCloseTween then
						hub.ReducedMotionCloseTween:Cancel()
						hub.ReducedMotionCloseTween = nil
					end

					hub.Shield.Parent = hub.CanvasGroup
					hub.CanvasGroup.Visible = true

					local tweenInfo = TweenInfo.new(0.25)
					local goal = { GroupTransparency = 1 }
					hub.ReducedMotionCloseTween = TweenService:Create(hub.CanvasGroup, tweenInfo, goal)
					hub.ReducedMotionCloseTween:Play()
					hub.ReducedMotionCloseTween.Completed:Connect(function(playbackState)
						if playbackState == Enum.PlaybackState.Completed then
							hub.Shield.Position = SHIELD_INACTIVE_POSITION

							hub.Shield.Visible = hub.Visible
							hub.Shield.Parent = hub.ClippingShield
							hub.ReducedMotionCloseTween = nil
						end
						hub.CanvasGroup.Visible = false
					end)

					handleShieldClose()
				else
					if v2.ChromeEnabled and v2.FFlagEnableConsoleExpControls then
						local Service = require(RobloxGui.Modules.Chrome.Service)
						Service:setShortcutBar(nil)
					end
					local easingDirection = Enum.EasingDirection.In
					local easingStyle = Enum.EasingStyle.Quad
					if shouldCloseShieldWithSideSheet(result) then -- inferred equivalent call
						easingDirection = Enum.EasingDirection.Out
						easingStyle = Enum.EasingStyle.Quart
					end

					hub.Shield:TweenPositionInternal(
						SHIELD_INACTIVE_POSITION,
						easingDirection,
						easingStyle,
						shieldCloseTweenTime,
						true,
						function()
							hub.Shield.Visible = hub.Visible
							handleShieldClose()
						end
					)
				end

				if not v2.FFlagSettingsHubIndependentBackgroundVisibility and hub.DarkenBackground then
					local tweenInfo = TweenInfo.new(
						shieldCloseTweenTime,
						Enum.EasingStyle.Quart,
						Enum.EasingDirection.Out
					)

					if hub.DarkenBackgroundTween then
						hub.DarkenBackgroundTween:Cancel()
					end
					hub.DarkenBackgroundTween = TweenService:Create(hub.DarkenBackground, tweenInfo, {
						BackgroundTransparency = 1,
					})
					hub.DarkenBackgroundTween:Play()
				end
			end

			if lastInputTypeChangedConnection then
				lastInputTypeChangedConnection:disconnect()
			end

			if v2.isInExperienceUIVREnabled then
				if not v2.InExperienceUIVRIXP:isMovePanelToCenter() and not VRService.VREnabled then
					PlayerListManager:HideTemp("SettingsMenu", false)
					ChatSelector:HideTemp("SettingsMenu", false)
				end
			else
				PlayerListManager:HideTemp("SettingsMenu", false)

				ChatSelector:HideTemp("SettingsMenu", false)
			end

			if not VRService.VREnabled then
				MouseIconOverrideService.pop(SettingsHubCursorOverride)
			end

			hub:CloseReactPage()

			clearMenuStack()

			if not isSideSheetEnabled then
				ContextActionService:UnbindCoreAction("RbxSettingsHubSwitchTab")
			end
			ContextActionService:UnbindCoreAction("RbxSettingsHubStopCharacter")
			ContextActionService:UnbindCoreAction("RbxSettingsScrollHotkey")
			removeBottomBarBindings(0.4) -- inferred equivalent call

			GuiService.SelectedCoreObject = nil

			hub.GameSettingsPage:CloseSettingsPage()
		end

		local v5 = {
			source = source,
			playsessionid = hub.playSessionId,
			universeid = tostring(game.GameId),
		}

		if flag4 then
			if visible then
				RbxAnalyticsService:SetRBXEventStream(
					Constants.AnalyticsTargetName,
					Constants.AnalyticsMenuOpenName,
					Constants.AnalyticsMenuActionName,
					v5
				)
				if v2.GetFFlagEnableLeaveGameUpsellEntrypoint() then
					task.spawn(checkLeaveGameUpsell)
				end
			else
				RbxAnalyticsService:SetRBXEventStream(
					Constants.AnalyticsTargetName,
					Constants.AnalyticsMenuCloseName,
					Constants.AnalyticsMenuActionName,
					v5
				)
			end
		end
	end

	function hub:SetVisibility(visible, p, currentPage, p2, source)
		if hub.Visible == visible then return end

		setVisibilityInternal(visible, p, currentPage, p2, source)
	end

	function hub:SetBackgroundVisibility(visible, p)
		local isFadingOutSideSheetDarkenBackground = FFlagKeepSideSheetOpenBesideMenu
			and visible
			and hub._isFadingOutSideSheetDarkenBackground
		if hub.DarkenBackground.Visible == visible and not isFadingOutSideSheetDarkenBackground then
			return
		end

		fn5(visible, p)
	end

	function hub:GetVisibility()
		return hub.Visible
	end

	function hub:ToggleVisibility(p, source)
		setVisibilityInternal(not hub.Visible, nil, nil, p, source)
	end

	function hub:ReplaceWithWindowBesideSideSheet()
		hub._keepSideSheetOpenForMenuReplacement = true
		setVisibilityInternal(false, true)
	end

	function hub:CloseForSideSheet()
		hub._animateCloseWithSideSheet = true
		setVisibilityInternal(false)
	end

	if FFlagKeepSideSheetOpenBesideMenu then
		hub._sideSheetDimEffectDispose = Signals.createEffect(function(p)
			local hasRoom = getSideSheetVisibility(p) and getHasRoomForPeoplePage(p)
			if hasRoom then
				if not hub._isDarkenBackgroundHeldForSideSheet then
					hub._isDarkenBackgroundHeldForSideSheet = true
					hub._isFadingOutSideSheetDarkenBackground = false
					if hub.DarkenBackground and hub.DarkenBackground:IsA("GuiButton") then
						hub.DarkenBackground.Modal = true
					end
					fadeDarkenBackgroundWithSideSheet(true)
				end
			elseif hub._isDarkenBackgroundHeldForSideSheet then
				hub._isDarkenBackgroundHeldForSideSheet = false
				if hub.DarkenBackground and hub.DarkenBackground:IsA("GuiButton") then
					hub.DarkenBackground.Modal = false
				end
				local currentPageName = getCurrentPageName() -- inferred equivalent call
				local doesMenuStayOpenAloneOnSideSheetRelease2 = doesMenuStayOpenAloneOnSideSheetRelease(
					hub.Visible,
					currentPageName,
					RobloxGui.AbsoluteSize.X
				)
				local v = InExperienceAppChatModal:getVisible()
					and getWindowShownBesideSideSheet(false) ~= IntegrationIds.ConnectDropdown
				if not doesMenuStayOpenAloneOnSideSheetRelease2 and not v then
					fadeDarkenBackgroundWithSideSheet(false)
				end
			end

			if v2.FFlagSideSheetScrimCoversSafeZone and hub._updateSystemScrimVisibility then
				hub._updateSystemScrimVisibility()
			end
		end)
	end

	function hub:AddToMenuStack(currentPage)
		if hub.MenuStack[#hub.MenuStack] ~= currentPage then
			hub.MenuStack[#hub.MenuStack + 1] = currentPage
		end
	end

	function hub:InviteToGame()
		local isInviteFriends = FFlagKeepSideSheetOpenBesideMenu
			and getWindowShownBesideSideSheet(false) == IntegrationIds.InviteFriends

		local v = FFlagKeepSideSheetOpenBesideMenu
			and not isInviteFriends
			and hub.Visible
			and shouldInsetMenuForSideSheet()
		local flag = false
		local function releaseUnpositionableInviteClaim() -- 2 equivalent calls inferred from this helper
			if isInviteFriends then
				setWindowShownBesideSideSheet(nil)
			end
		end

		if
			game:GetEngineFeature("PlatformFriendsService")
			and PlatformFriendsService
			and PlatformFriendsService:IsInviteFriendsEnabled()
		then
			if FFlagKeepSideSheetOpenBesideMenu then
				releaseUnpositionableInviteClaim() -- inferred equivalent call
			end
			PlatformFriendsService:ShowInviteFriendsUI()
		elseif UserInputService:GetPlatform() == Enum.Platform.XBoxOne then
			if FFlagKeepSideSheetOpenBesideMenu then
				releaseUnpositionableInviteClaim() -- inferred equivalent call
			end
			if PlatformService then
				PlatformService:PopupGameInviteUI()
			end
		else
			if v then
				flag = true

				setDidSideSheetOpenWithPeoplePage(false)
				setWindowShownBesideSideSheet(IntegrationIds.InviteFriends)
				hub:ReplaceWithWindowBesideSideSheet()
				hub:SetVisibility(false)
			elseif not isInviteFriends and (not v2.FFlagAddInviteFriendsIntegration or hub.Visible) then
				hub:ToggleVisibility()
			end
			GameInviteModalManager:openModal({ trigger = GameInviteConstants.Triggers.GameMenu })
			if v2.FFlagEnableConsoleExpControls and v2.ChromeEnabled then
				local Service = require(RobloxGui.Modules.Chrome.Service)
				Service:setShortcutBar(nil)
			end
		end

		if FFlagKeepSideSheetOpenBesideMenu then
			if shouldDismissPairedSideSheetAfterInvite(
				isSideSheetPairedWithPeoplePage(), -- inferred equivalent call
				isInviteFriends,
				flag
			) then
				toggleSideSheet(false)
			end
		elseif isSideSheetPairedWithPeoplePage() then -- inferred equivalent call
			toggleSideSheet(false)
		end
	end

	function hub:PopMenu(_, p, source)
		if hub.MenuStack and #hub.MenuStack > 0 then
			local menu = hub.MenuStack[#hub.MenuStack]

			if type(menu) ~= "table" then
				poppedMenu:Fire(menu)
			end

			table.remove(hub.MenuStack, #hub.MenuStack)
			hub:SwitchToPage(hub.MenuStack[#hub.MenuStack], true, 1, p)
			if #hub.MenuStack == 0 then
				if v2.FFlagAddUILessMode then
					hub:SetVisibility(false, nil, nil, nil, source)
				else
					hub:SetVisibility(false)
				end

				hub.Pages.CurrentPage:Hide(0, 0, nil, nil, hub.PageViewInnerFrame)
			elseif v2.ChromeEnabled and v2.FFlagEnableConsoleExpControls then
				local Service = require(RobloxGui.Modules.Chrome.Service)
				local Constants = require(RobloxGui.Modules.Chrome.ChromeShared.Unibar.Constants)
				Service:setShortcutBar(Constants.TILTMENU_SHORTCUTBAR_ID)
			end
		else
			hub.MenuStack = {}
			poppedMenu:Fire()
			if v2.FFlagAddUILessMode then
				hub:ToggleVisibility(nil, source)
			else
				hub:ToggleVisibility(source)
			end
		end
	end

	function hub:ShowShield()
		local backgroundTransparency2
		if if v2.FFlagVRFlatPresentationCoreScripts then VRService.VREnabled else UserInputService.VREnabled then
			backgroundTransparency2 = 1
		else
			backgroundTransparency2 = backgroundTransparency
		end

		hub.Shield.BackgroundTransparency = backgroundTransparency2
	end

	function hub:HideShield()
		hub.Shield.BackgroundTransparency = 1
	end

	function hub:ShowReactPage()
		if hub.reactPage then
			hub.reactPageAnalytics:openPage(hub.reactPage.name)
		end

		hub.ReactPage.Visible = true
		hub.Page.Visible = false
	end

	function hub:HideReactPage()
		if hub.reactPage then
			hub.reactPageAnalytics:closePage(hub.reactPage.name)
		end
		local visible = hub.ReactPage.Visible
		hub.ReactPage.Visible = false
		hub.Page.Visible = true
		if hub.Pages.CurrentPage and visible and hub.Visible then
			hub.Pages.CurrentPage:SelectARow(true)
		end
	end

	function hub:MountReactPage()
		ReactPageSignal(false).setCurrentReactPage(nil)
		if hub.reactPageRoot then
			hub:UnmountReactPage()
		end
		hub.reactPageRoot = ReactRoblox.createRoot(hub.ReactPage)
	end

	function hub:UnmountReactPage()
		if hub.reactPageRoot then
			hub.reactPageRoot:unmount()
			hub.reactPageRoot = nil
		end
	end

	function hub:CloseReactPage()
		hub:HideReactPage()
		hub:UnmountReactPage()
	end

	function hub:SwitchToReactPage(reactPage, p, flag: boolean?)
		if flag then
			hub:UnmountReactPage()
		elseif reactPage then
			hub.reactPage = reactPage

			if not hub.reactPageRoot then
				hub:MountReactPage()
			end

			hub.reactPageRoot:render(reactPage:createPage(p))
		end
		hub:ShowReactPage()
	end

	hub.GameSettingsPageReorderIXPFetched = false
	local settingsShowSignalConnection, v4
	local function enableVR()
		local vrHub = require(CorePackages.Workspace.Packages.VrCommon).VRHub
		local panel3D = require(CorePackages.Workspace.Packages.VrCommon).Panel3D
		local settingsMenu = panel3D.Get("SettingsMenu")
		settingsMenu:ResizeStuds(4, 4, 250)
		settingsMenu:SetType(panel3D.Type.Standard)
		settingsMenu:SetVisible(false)
		settingsMenu:SetCanFade(false)

		hub.ClippingShield.Parent = settingsMenu:GetGUI()
		hub.Shield.Parent.ClipsDescendants = false
		hub.VRShield.Visible = true
		hub:HideShield()

		settingsShowSignalConnection = hub.SettingsShowSignal:connect(function(flag)
			if flag then
				settingsMenu:SetVisible(true)

				vrHub:FireModuleOpened("SettingsMenu")
			else
				settingsMenu:SetVisible(false)

				vrHub:FireModuleClosed("SettingsMenu")
			end
		end)

		vrHub.ModuleOpened.Event:connect(function(kind)
			if kind ~= "SettingsMenu" then
				hub:SetVisibility(false)
			end
		end)
	end
	local function disableVR()
		hub.ClippingShield.Parent = RobloxGui
		hub.Shield.Parent.ClipsDescendants = true
		hub.VRShield.Visible = false
		hub:ShowShield()

		if settingsShowSignalConnection then
			settingsShowSignalConnection:disconnect()
			settingsShowSignalConnection = nil
		end
		if v4 then
			v4:disconnect()
			v4 = nil
		end

		local panel3D = require(CorePackages.Workspace.Packages.VrCommon).Panel3D
		local settingsMenu = panel3D.Get("SettingsMenu")
		settingsMenu:SetVisible(false)
	end

	local function refreshForSpatialUI() -- 2 equivalent calls inferred from this helper
		onScreenSizeChanged()
		onPreferredTransparencyChanged() -- inferred equivalent call
	end

	local function OnVREnabled(kind: string)
		if kind == "VREnabled" then
			if if v2.FFlagVRFlatPresentationCoreScripts then VRService.VREnabled else UserInputService.VREnabled then
				if v2.isInExperienceUIVREnabled then
					hub.SettingsUIDelegate:enableVR()
					refreshForSpatialUI() -- inferred equivalent call
				else
					enableVR()
				end
			elseif v2.isInExperienceUIVREnabled then
				hub.SettingsUIDelegate:disableVR()
				refreshForSpatialUI() -- inferred equivalent call
			else
				disableVR()
			end
		end
	end
	if v2.FFlagVRFlatPresentationCoreScripts then
		VRService:GetPropertyChangedSignal("VREnabled"):Connect(function()
			OnVREnabled("VREnabled")
		end)
	else
		UserInputService.Changed:connect(OnVREnabled)
	end
	OnVREnabled("VREnabled")

	hub.ResetCharacterPage:SetHub(hub)

	if InExperienceCapabilities.canNavigateHome then
		hub.LeaveGamePage:SetHub(hub)
	end

	if v2.GetFFlagEnableLeaveGameUpsellEntrypoint() then
		hub.LeaveGameUpsellPage:SetHub(hub)
	end

	hub.GameSettingsPage = require(RobloxGui.Modules.Settings.Pages.GameSettingsWrapper)
	hub.GameSettingsPage:SetHub(hub)

	hub.ReportAbusePage = require(RobloxGui.Modules.Settings.Pages.ReportAbuseMenuContainerPage)
	hub.ReportAbusePage:SetHub(hub)

	hub.ReportSentPage = require(RobloxGui.Modules.Settings.Pages.ReportSentPage)
	hub.ReportSentPage:SetHub(hub)

	hub.ReportSentPageV2 = require(RobloxGui.Modules.Settings.Pages.ReportSentPageV2)
	hub.ReportSentPageV2:SetHub(hub)

	hub.HelpPage = require(RobloxGui.Modules.Settings.Pages.HelpWrapper)
	hub.HelpPage:SetHub(hub)
	if v2.FFlagHelpPageIXPExposure then
		hub.HelpPageIXPFetched = false
	end

	if InExperienceCapabilities.canListPeopleInSameServer then
		hub.PlayersPage = require(RobloxGui.Modules.Settings.Pages.PeopleWrapper)
		hub.PlayersPage:SetHub(hub)
	end

	if v2.FFlagAddIEMProfilePage then
		hub.PlayerProfilePage = require(RobloxGui.Modules.Settings.Pages.PlayerProfile)
	end

	if not v2.isExitModalRemoved and isSubjectToDesktopPolicies() then
		hub.ExitModalPage = require(RobloxGui.Modules.Settings.Pages.ExitModal)
		hub.ExitModalPage:SetHub(hub)
	end

	if
		not v2.FFlagRemoveLeaveGameToHomePage
		and isSubjectToDesktopPolicies()
		and InExperienceCapabilities.canNavigateHome
	then
		hub.LeaveGameToHomePage = require(RobloxGui.Modules.Settings.Pages.LeaveGameToHome)
		hub.LeaveGameToHomePage:SetHub(hub)
	end

	local result = CapturesPolicy.PolicyImplementation.read()
	local eligibleForCapturesFeature
	if result then
		eligibleForCapturesFeature = CapturesPolicy.Mapper(result).eligibleForCapturesFeature()
	else
		eligibleForCapturesFeature = false
	end

	local fFlagFixSpatialUICaptures = v2.isInExperienceUIVREnabled and v2.FFlagFixSpatialUICaptures

	local cloudClientService = if v2.FFlagUseUIOverlayForCloudPlay then getCloudClientService() else nil

	if
		cloudClientService
		and cloudClientService.IsCloudClient
		and (not fFlagFixSpatialUICaptures or not isSpatial())
	then
		local CapturesPageWrapper = require(RobloxGui.Modules.Settings.Pages.CapturesPageWrapper)
		CapturesPageWrapper:ShowUnavailable(hub, hub.PageViewClipper)
		hub.CapturesPage = CapturesPageWrapper
	elseif eligibleForCapturesFeature and (not fFlagFixSpatialUICaptures or not isSpatial()) then
		local CapturesPageWrapper = require(RobloxGui.Modules.Settings.Pages.CapturesPageWrapper)

		local function closeSettingsMenu()
			hub:SetVisibility(false, true)
		end

		hub.CapturesApp = CapturesApp
		hub.CapturesApp.mountMenuPage(CapturesPageWrapper.Page, closeSettingsMenu, v2.ChromeEnabled)

		hub.CapturesPage = CapturesPageWrapper
		hub.CapturesPage:ConnectHubToApp(hub, hub.PageViewClipper, hub.CapturesApp)
	end

	if v2.FFlagIntegrateTraversalHistoryInSideSheet then
		hub.TraversalHistoryPage = require(RobloxGui.Modules.Settings.Pages.TraversalHistoryWrapper)()
		hub.TraversalHistoryPage:SetHub(hub)
	end

	if hub.PlayersPage then
		hub:AddPage(hub.PlayersPage)
	end

	hub:AddPage(hub.ResetCharacterPage)

	if hub.LeaveGamePage then
		hub:AddPage(hub.LeaveGamePage)
	end

	if v2.GetFFlagEnableLeaveGameUpsellEntrypoint() and hub.LeaveGameUpsellPage then
		hub:AddPage(hub.LeaveGameUpsellPage)
	end

	hub:AddPage(hub.GameSettingsPage)

	if hub.CapturesPage then
		hub:AddPage(hub.CapturesPage)
	end

	if hub.ReportAbusePage then
		hub:AddPage(hub.ReportAbusePage)
	end
	if hub.ReportSentPage then
		hub:AddPage(hub.ReportSentPage)
	end
	if hub.ReportSentPageV2 then
		hub:AddPage(hub.ReportSentPageV2)
	end

	hub:AddPage(hub.HelpPage)
	if not v2.isExitModalRemoved and hub.ExitModalPage then
		hub:AddPage(hub.ExitModalPage)
	end

	if not v2.FFlagRemoveLeaveGameToHomePage and hub.LeaveGameToHomePage then
		hub:AddPage(hub.LeaveGameToHomePage)
	end

	if hub.TraversalHistoryPage then
		hub:AddPage(hub.TraversalHistoryPage)
	end

	hub:InitInPage(hub:GetFirstPageWithTabHeader())
	if not v2.isNewInGameMenuEnabled() and (not v2.FFlagAddUILessMode or v2.FIntAddUILessModeVariant == 0) then
		local function fn6(_, userInputState, _)
			if userInputState ~= Enum.UserInputState.Begin then return end

			if
				(v2.FFlagShowSwitchServerButton or isPioneerLaunch())
				and GetSwitchServerStore(false).isConfirmationOpen(false)
			then
				return
			end
			if isSideSheetEnabled then
				if getSideSheetVisibility() then
					if
						isSideSheetPairedWithPeoplePage() and getIsPeoplePageOpen() -- inferred equivalent call
						or FFlagKeepSideSheetOpenBesideMenu and shouldInsetMenuForSideSheet()
					then
						hub:SetVisibility(false)
					else
						toggleSideSheet(false)
					end
				elseif hub.MenuStack and #hub.MenuStack > 0 then
					if v2.FFlagAddUILessMode then
						hub:PopMenu(false, true, Constants.AnalyticsMenuOpenTypes.Keyboard)
					else
						hub:PopMenu(false, true)
					end
				else
					toggleSideSheet(true)
				end
			elseif v2.FFlagAddUILessMode then
				hub:PopMenu(false, true, Constants.AnalyticsMenuOpenTypes.Keyboard)
			else
				hub:PopMenu(false, true)
			end
		end
		ContextActionService:BindCoreAction("RBXEscapeMainMenu", fn6, false, Enum.KeyCode.Escape)
	end

	local viewer = require(CorePackages.Workspace.Packages.BuildExperiencePlaytestLaunch.teamCreateUtils).isViewer()
	GuiService.ShowLeaveConfirmation:connect(function()
		if viewer then
			return
		end
		if isSideSheetEnabled then
			if getSideSheetVisibility() then
				if
					isSideSheetPairedWithPeoplePage() and getIsPeoplePageOpen() -- inferred equivalent call
					or FFlagKeepSideSheetOpenBesideMenu and shouldInsetMenuForSideSheet()
				then
					hub:SetVisibility(false)
				else
					toggleSideSheet(false)
				end
			elseif #hub.MenuStack > 0 then
				hub:PopMenu(false, true)
			else
				toggleSideSheet(true)
			end
		elseif #hub.MenuStack == 0 then
			hub:SetVisibility(true, nil, nil, nil, Constants.AnalyticsMenuOpenTypes.GamepadLeaveGame)
			hub:SwitchToPage(hub:GetFirstPageWithTabHeader(), nil, 1)
		else
			hub:PopMenu(false, true)
		end
	end)

	ContextActionService:BindCoreAction(
		"Open Dev Console",
		toggleDevConsole,
		false,
		Enum.KeyCode.F9
	)

	ContextActionService:BindCoreAction(
		"Show Quick Profiler",
		toggleQuickProfilerFromHotkey,
		false,
		Enum.KeyCode.F7
	)

	UserInputService.InputBegan:connect(function(input)
		if
			(
				input.KeyCode == Enum.KeyCode.Left
				or input.KeyCode == Enum.KeyCode.Right
				or input.KeyCode == Enum.KeyCode.Up
				or input.KeyCode == Enum.KeyCode.Down
			)
			and hub.Visible
			and hub.Active
			and hub.Pages.CurrentPage
			and GuiService.SelectedCoreObject == nil
		then
			hub.Pages.CurrentPage:SelectARow()
		end
	end)

	local done = false
	local function logExitModalIXPExposureOnce() -- 3 equivalent calls inferred from this helper
		if done then
			return
		end
		done = true
		IXPServiceWrapper:LogFlagLinkedUserLayerExposure(v2.GetFStringExitModalIXPLayer())
	end

	if v2.isExitModalRemoved and isSubjectToDesktopPolicies() then
		game:GetService("GuiService").NativeClose:Connect(function()
			if v2.FFlagEnableExitModalExposure then
				logExitModalIXPExposureOnce() -- inferred equivalent call
			end
			leaveGame(false, { shouldNativeExit = true })
		end)

		if hub.FullScreenTitleBar then
			hub.FullScreenTitleBar = SettingsFullScreenTitleBar.update(hub.FullScreenTitleBar, {
				onClose = function()
					if v2.FFlagEnableExitModalExposure then
						logExitModalIXPExposureOnce() -- inferred equivalent call
					end
					leaveGame(false, { shouldNativeExit = true })
				end,
			})
		end
	elseif hub.ExitModalPage then
		local function showExitModal()
			if v2.FFlagEnableExitModalExposure then
				logExitModalIXPExposureOnce() -- inferred equivalent call
			end
			hub.HubBar.Visible = false
			removeBottomBarBindings()
			if hub:GetVisibility() then
				hub:AddToMenuStack(hub.Pages.CurrentPage)
				hub:SwitchToPage(hub.ExitModalPage, nil, 1, true)
			else
				hub:SetVisibility(true, nil, hub.ExitModalPage, false)
			end
		end
		local function handleNativeExit()
			if hub:GetVisibility() and hub.Pages.CurrentPage == hub.ExitModalPage then
				if v2.FFlagEnableInGameMenuDurationLogger then
					PerfUtils.leavingGame()
				end
				unmountMenuButtons() -- inferred equivalent call
				if hub.PlayersPage then
					hub.PlayersPage:UnmountMenuButtonsContainer()
				end
				hub.ExitModalPage.LeaveAppFunc(true)
			else
				showExitModal()
			end
		end

		game:GetService("GuiService").NativeClose:Connect(handleNativeExit)

		if hub.FullScreenTitleBar then
			hub.FullScreenTitleBar = SettingsFullScreenTitleBar.update(hub.FullScreenTitleBar, {
				onClose = handleNativeExit,
			})
		end
	end

	if v2.GetFFlagEnableAppChatInExperience() then
		local eventConnection2

		hub.SettingsShowSignal:connect(function(flag)
			if flag then
				eventConnection2 = InExperienceAppChatModal.default.visibilitySignal.Event:Connect(function(flag)
					if v2.FFlagAppChatLeaveMenuHandoffToSideSheet and isAppChatShownBesideSideSheet() then
						return
					end
					if flag and hub.Visible then
						hub:SetVisibility(false, true)
					end
				end)
			elseif eventConnection2 then
				eventConnection2:Disconnect()
				eventConnection2 = nil
			end
		end)
	end
	hub.InExperienceMenuReact = Create("Folder")({
		Name = "InExperienceMenuReact",
		Parent = hub.ClippingShield,
	})

	local root = ReactRoblox.createRoot(hub.InExperienceMenuReact)
	root:render(React.createElement(InExperienceMenuReact, nil, {
		InExperienceMenuReactPage = React.createElement(InExperienceMenuReactPage, {
			onMount = function() hub:SwitchToReactPage(nil, nil, true) end,
			onUnmount = function()
				hub:CloseReactPage()
				ReactPageSignal(false).setCurrentReactPage(nil)
			end,
			mountTo = hub.ReactPage,
		}),
	}))

	return hub
end

local SettingsHub = {}

SettingsHub.ModuleName = "SettingsMenu"
SettingsHub.KeepVRTopbarOpen = true
SettingsHub.VRIsExclusive = true
SettingsHub.VRClosesNonExclusive = true
SettingsHub.SetVisibility = nil
VRHub:RegisterModule(SettingsHub)

VRHub.ModuleOpened.Event:connect(function(p)
	if p ~= SettingsHub.ModuleName and VRHub:GetModule(p).VRIsExclusive then
		SettingsHub:SetVisibility(false)
	end
end)

local settingsHub = CreateSettingsHub()

if FFlagSideSheetOpenPeoplePage or FFlagKeepSideSheetOpenBesideMenu then
	setupPeoplePageOpenTracking(settingsHub)
end
if FFlagSideSheetOpenPeoplePage then
	setupInGameMenuPeoplePageActions(settingsHub)
end
if FFlagKeepSideSheetOpenBesideMenu then
	setupMenuBesideSideSheet(settingsHub)
end

function SettingsHub:GetExperienceControlStore()
	return settingsHub:GetExperienceControlStore()
end

function SettingsHub:SetVisibility(p, p2, value, p3, p4)
	settingsHub:SetVisibility(p, p2, value, p3, p4)
end

function SettingsHub:SetBackgroundVisibility(p, p2)
	settingsHub:SetBackgroundVisibility(p, p2)
end

function SettingsHub:ToggleVisibility(p, p2)
	settingsHub:ToggleVisibility(p, p2)
end

function SettingsHub:SwitchToPage(p, p2, p3, p4)
	if FFlagKeepSideSheetOpenBesideMenu then
		local v = if p3 == nil then 1 else p3
		settingsHub:SwitchToPage(p, p2, v, p4)
	else
		settingsHub:SwitchToPage(p, p2, 1)
	end
end

if v2.FFlagAddUILessMode and v2.FIntAddUILessModeVariant ~= 0 then
	function SettingsHub:PopMenu(p, p2, p3)
		return settingsHub:PopMenu(p, p2, p3)
	end
end

function SettingsHub:GetVisibility()
	return settingsHub.Visible
end

function SettingsHub:ShowShield()
	settingsHub:ShowShield()
end

function SettingsHub:HideShield()
	settingsHub:HideShield()
end

function SettingsHub:GetRespawnBehaviour()
	return settingsHub:GetRespawnBehaviour()
end

function SettingsHub:CloseReactPage()
	settingsHub:CloseReactPage()
end

function SettingsHub:SwitchToReactPage(p, p2, p3)
	settingsHub:SwitchToReactPage(p, p2, p3)
end

if v2.FFlagAddInviteFriendsIntegration then
	function SettingsHub:InviteToGame()
		settingsHub:InviteToGame()
	end
end

SettingsHub.RespawnBehaviourChangedEvent = settingsHub.RespawnBehaviourChangedEvent

SettingsHub.SettingsShowSignal = settingsHub.SettingsShowSignal

SettingsHub.CurrentPageSignal = settingsHub.CurrentPageSignal

SettingsHub.SettingsShowEvent = Instance.new("BindableEvent")

settingsHub.SettingsShowSignal:connect(function(p)
	SettingsHub.SettingsShowEvent:Fire(p)
end)

SettingsHub.Instance = settingsHub

return SettingsHub