local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local GuiService = game:GetService("GuiService")
local CorePackages = game:GetService("CorePackages")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local VRService = game:GetService("VRService")
local SoundService = game:GetService("SoundService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local userSettings = UserSettings()
local gameSettings = userSettings.GameSettings
local VideoCaptureService = game:GetService("VideoCaptureService")
local UserGameSettings = userSettings:GetService("UserGameSettings")
local Url = require(CorePackages.Workspace.Packages.CoreScriptsCommon).Url
local TextChatService = game:GetService("TextChatService")
local SafetyService = game:GetService("SafetyService")
local ExperienceStateCaptureService
if game:GetEngineFeature("CaptureModeEnabled") then
	ExperienceStateCaptureService = game:GetService("ExperienceStateCaptureService")
end

local isInExperienceUIVREnabled = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).isInExperienceUIVREnabled

local LocalizationService = game:GetService("LocalizationService")
local Localization = require(CorePackages.Workspace.Packages.InExperienceLocales).Localization
local localization
localization = Localization.new(LocalizationService.RobloxLocaleId)

local getCamMicPermissions = require(RobloxGui.Modules.Settings.getCamMicPermissions)
local isCamEnabledForUserAndPlace = require(RobloxGui.Modules.Settings.isCamEnabledForUserAndPlace)
local renderSettingsHeader = require(RobloxGui.Modules.Settings.Components.renderSettingsHeader)
local renderSettingsDivider = require(RobloxGui.Modules.Settings.Components.renderSettingsDivider)

local FFlagEnablePioneerIGMSettingsBanner = require(RobloxGui.Modules.Settings.Flags.FFlagEnablePioneerIGMSettingsBanner)
local renderMoreSettingsBanner
if FFlagEnablePioneerIGMSettingsBanner and require(CorePackages.Workspace.Packages.PioneerUtils).isPioneerLaunch() then
	renderMoreSettingsBanner = require(RobloxGui.Modules.Settings.Components.renderMoreSettingsBanner)
end

local isPioneerIGMAccountSectionEnabled = require(RobloxGui.Modules.Settings.Flags.isPioneerIGMAccountSectionEnabled)
local AccountSectionInitializer
if isPioneerIGMAccountSectionEnabled() then
	AccountSectionInitializer = require(RobloxGui.Modules.Settings.Pages.GameSettingsRowInitializers.AccountSectionInitializer)
end
local default = require(CorePackages.Workspace.Packages.PermissionsProtocol).PermissionsProtocol.default
local isVoiceFocused = require(CorePackages.Workspace.Packages.CrossExperience).Utils.isVoiceFocused
local observeIsVoiceFocused = require(CorePackages.Workspace.Packages.CrossExperience).Utils.observeIsVoiceFocused

local cameraDevicePermissionGrantedSignal = require(CoreGui.RobloxGui.Modules.Settings.cameraDevicePermissionGrantedSignal)
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local GetFFlagEnablePartyVoiceVolumeOnlyWhenInEligibleParty = SharedFlags.GetFFlagEnablePartyVoiceVolumeOnlyWhenInEligibleParty
local GetFFlagEnableCrossExpVoice = SharedFlags.GetFFlagEnableCrossExpVoice
local GetFFlagSelfViewCameraSettings = SharedFlags.GetFFlagSelfViewCameraSettings
local GetFFlagAlwaysShowVRToggle = require(RobloxGui.Modules.Flags.GetFFlagAlwaysShowVRToggle)

local GetFIntDebounceDisconnectButtonDelay = require(RobloxGui.Modules.Flags.GetFIntDebounceDisconnectButtonDelay)
local GetFIntDebounceAIRephraseSettingDelay = require(RobloxGui.Modules.Flags.GetFIntDebounceAIRephraseSettingDelay)
local GetFIntDebounceChatSummariesSettingDelay = require(RobloxGui.Modules.Flags.GetFIntDebounceChatSummariesSettingDelay)
local TouchEnabled = UserInputService.TouchEnabled
local GetFFlagFixSeamlessVoiceIntegrationWithPrivateVoice = SharedFlags.GetFFlagFixSeamlessVoiceIntegrationWithPrivateVoice
local FFlagIEMTabFocusNav = SharedFlags.FFlagIEMTabFocusNav
local defineFastFlag = game:DefineFastFlag("ShowAntiHarassmentSettings", false)
local GetFFlagEnablePlayerNamesEnabledSetting = require(RobloxGui.Modules.Settings.Flags.GetFFlagEnablePlayerNamesEnabledSetting)
local FFlagUpdatePeopleNamesSettingCopy = require(RobloxGui.Modules.Settings.Flags.FFlagUpdatePeopleNamesSettingCopy)
local FFlagBadgeVisibilitySettingEnabled = SharedFlags.FFlagBadgeVisibilitySettingEnabled
local defineFastFlag2 = game:DefineFastFlag("HideVoiceChatSelectorForFae_AEGIS2", false)
local defineFastFlag3 = game:DefineFastFlag("CenterShiftLockOverride", true)
local defineFastFlag4 = game:DefineFastFlag("VoiceChatSelectorReconnectFocus2_AEGIS2", false)
local defineFastFlag5 = game:DefineFastFlag("MicroProfilerReadOnlyInformationLabel", false)
local FFlagEnableModerateChatRemoteEvent = SharedFlags.FFlagEnableModerateChatRemoteEvent
local defineFastFlag6 = game:DefineFastFlag("VoiceSelectorAvailableAfterFae", false)
local defineFastFlag7 = game:DefineFastFlag("InGameGraphicsFollowsSavedQuality", false)
local defineFastFlag8 = game:DefineFastFlag("DifferentiateVoiceSelectorSystemAndUser", false)
local defineFastFlag9 = game:DefineFastFlag("DeferProgrammaticChange", false)
local FFlagRenameVolumeToMainVolume = require(RobloxGui.Modules.Flags.FFlagRenameVolumeToMainVolume)
local FFlagAIRephraseSettingEnabled = require(CorePackages.Workspace.Packages.SharedFlags).FFlagAIRephraseSettingEnabled
local FFlagChatSummariesSettingEnabled = SharedFlags.FFlagChatSummariesSettingEnabled

local fFlagExpChatDictation = SharedFlags.FFlagExpChatDictationVoiceTypingModeSetting
	and (SharedFlags.FFlagExpChatDictation or SharedFlags.FFlagExpChatContinuousDictation)
local FFlagVoiceRewarmTelemetry = SharedFlags.FFlagVoiceRewarmTelemetry
local defineFastFlag10 = game:DefineFastFlag("DebounceVoiceSelectorIndexChange", false)
local defineFastFlag11 = game:DefineFastFlag("VoiceSelectorIgnoreFailedStateDisconnect", false)
local FFlagAddFromUserToIndexChanged = require(RobloxGui.Modules.Settings.Flags.FFlagAddFromUserToIndexChanged)
local v = game:DefineFastFlag("VoiceConnectSelectorUserIntent", false) and FFlagAddFromUserToIndexChanged

local defineFastFlag12 = game:DefineFastFlag("VoiceConnectSelectorDebounce", false)

local FFlagVoiceVolumeControlsEnableVoiceChatVolumeSlider = require(RobloxGui.Modules.Settings.Flags.FFlagVoiceVolumeControlsEnableVoiceChatVolumeSlider)

local FFlagFriendsCallingCallVolumeSlider = require(RobloxGui.Modules.Settings.Flags.FFlagFriendsCallingCallVolumeSlider)
local FriendsCallingService
local GetFriendsCallingStore
local FFlagFriendsCallingDebugTraceLua = false
local logFriendsCallingTelemetry
local FriendsCallingTelemetryEvent
local FriendsCallingTelemetryEventType
local FriendsCallingTelemetrySurface
if FFlagFriendsCallingCallVolumeSlider then
	FriendsCallingService = game:GetService("FriendsCallingService")
	GetFriendsCallingStore = require(CorePackages.Workspace.Packages.FriendsCalling.GetFriendsCallingStore)
	FFlagFriendsCallingDebugTraceLua = require(CorePackages.Workspace.Packages.FriendsCalling.FFlagFriendsCallingDebugTraceLua)
	logFriendsCallingTelemetry = require(CorePackages.Workspace.Packages.FriendsCalling.logFriendsCallingTelemetry)
	FriendsCallingTelemetryEvent = require(CorePackages.Workspace.Packages.FriendsCalling.FriendsCallingTelemetryEvent)
	FriendsCallingTelemetryEventType = require(CorePackages.Workspace.Packages.FriendsCalling.FriendsCallingTelemetryEventType)
	FriendsCallingTelemetrySurface = require(CorePackages.Workspace.Packages.FriendsCalling.FriendsCallingTelemetrySurface)
end

local defineFastFlag13 = game:DefineFastFlag("VoiceVolumeControlsFixSliderVisibilityOnEligibleGames", false)

local defineFastFlag14 = game:DefineFastFlag("VoiceVolumeControlsDisableInteractionWhenNoMasterVolume", false)

local fFlagVoiceVolumeControlsEnableVoiceVolumeImpressionsTelemetry = require(CorePackages.Workspace.Packages.VoiceChatCore).Flags.GetFFlagVoiceVolumeControlsEnableVoiceVolumeImpressionsTelemetry()

local FFlagVoiceVolumeControlsEnableNotAudibleVoiceChatVolumeToast = require(RobloxGui.Modules.VoiceChat.Flags.FFlagVoiceVolumeControlsEnableNotAudibleVoiceChatVolumeToast)

local defineFastFlag15 = game:DefineFastFlag("VoiceVolumeControlsSuppressInExperienceUiForPartyVoice", false)

local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local ixpManagerDefault = require(CorePackages.Workspace.Packages.CrossExperienceVoice).IXPManager.default
local isSpatial = require(CorePackages.Workspace.Packages.AppCommonLib).isSpatial

local GameSettingsConstants = require(RobloxGui.Modules.Settings.Resources.GameSettingsConstants)

local hasPartyVoiceVolume = ixpManagerDefault and ixpManagerDefault.getHasPartyVoiceVolume()

local Constants = require(
	RobloxGui:WaitForChild("Modules"):WaitForChild("InGameMenu"):WaitForChild("Resources"):WaitForChild("Constants")
)

local dict = {
	["Enum.SavedQualitySetting.Automatic"] = 0,
	["Enum.SavedQualitySetting.QualityLevel1"] = 1,
	["Enum.SavedQualitySetting.QualityLevel2"] = 2,
	["Enum.SavedQualitySetting.QualityLevel3"] = 3,
	["Enum.SavedQualitySetting.QualityLevel4"] = 4,
	["Enum.SavedQualitySetting.QualityLevel5"] = 5,
	["Enum.SavedQualitySetting.QualityLevel6"] = 6,
	["Enum.SavedQualitySetting.QualityLevel7"] = 7,
	["Enum.SavedQualitySetting.QualityLevel8"] = 8,
	["Enum.SavedQualitySetting.QualityLevel9"] = 9,
	["Enum.SavedQualitySetting.QualityLevel10"] = 10,
}

local function voiceChatVolumeToSlider(voiceChatVolume: number): number -- 4 equivalent calls inferred from this helper
	return math.floor(voiceChatVolume * 5 + 0.5)
end

local function voiceChatVolumeFromSlider(x: number): number -- 1 equivalent call inferred from this helper
	return x / 5
end

local set = {
	DevComputerMovementMode = true,
	DevComputerCameraMode = true,
	DevEnableMouseLock = true,
}
local set2 = {
	DevTouchMovementMode = true,
	DevTouchCameraMode = true,
}
local config = {
	DEFAULT_FOLLOW = "Default (Follow)",
	DEFAULT_CLASSIC = "Default (Classic)",
}

local config2 = {
	Input = "Input",
	Output = "Output",
}

local config3 = {
	DEFAULT_THUMBSTICK = "Default (Dynamic Thumbstick)",
	DEFAULT_KEYBOARD = "Default (Keyboard)",
	TAP_TO_MOVE = "Tap to Move",
	CLICK_TO_MOVE = "Click to Move",
}

local formatted = RobloxTranslator:FormatByKey("Feature.SettingsHub.TouchMovementMode.ClassicThumbstick")

local text = RobloxTranslator:FormatByKey("Feature.SettingsHub.LanguageSelection.Unavailable")
local robloxTranslatorText = RobloxTranslator:FormatByKey("CoreScripts.Feedback.EntryPoint.ButtonText")

local config4 = {
	On = 1,
	Off = 2,
}

local function getDefaultCameraMode(): string
	local isTouch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	if isTouch then
		return "Default (Follow)"
	end
	return "Default (Classic)"
end

local function getDefaultMovementMode()
	local isTouch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	if isTouch then
		return RobloxTranslator:FormatByKey(Constants.MovementModeDynamicThumbstickKey)
	end
	return "Default (Keyboard)"
end

local function getDefaultSelectToMove(): string
	local isTouch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	if isTouch then
		return "Tap to Move"
	end
	return "Click to Move"
end

local dict2 = { Disconnected = 1, Connected = 2 }

local SETTINGS_MENU_LAYOUT_ORDER = GameSettingsConstants.SETTINGS_MENU_LAYOUT_ORDER

local IXPServiceWrapper = require(CorePackages.Workspace.Packages.IxpServiceWrapper).IXPServiceWrapper

local GetFFlagChatTranslationSettingEnabled = require(RobloxGui.Modules.Flags.GetFFlagChatTranslationSettingEnabled)
local GetFStringChatTranslationLayerName = require(RobloxGui.Modules.Flags.GetFStringChatTranslationLayerName)
local GetFFlagChatTranslationHoldoutEnabled = require(RobloxGui.Modules.Flags.GetFFlagChatTranslationHoldoutEnabled)
local GetFFlagChatTranslationWaitForIXP = require(RobloxGui.Modules.Flags.GetFFlagChatTranslationWaitForIXP)
local GetFFlagChatTranslationForceSetting = require(RobloxGui.Modules.Flags.GetFFlagChatTranslationForceSetting)
local GetFFlagChatTranslationNewDefaults = require(RobloxGui.Modules.Flags.GetFFlagChatTranslationNewDefaults)

local textChatServiceSettingsSaved = game:GetEngineFeature("TextChatServiceSettingsSaved")
local ChatTranslationOptionsWithChatLanguageSwitcherInitializer = require(
	RobloxGui.Modules.Settings.Pages.GameSettingsRowInitializers.ChatTranslationOptionsWithChatLanguageSwitcherInitializer
)

local gameBasicSettingsFramerateCap = game:GetEngineFeature("GameBasicSettingsFramerateCap")
local ruUserScalePreferenceAPI = game:GetEngineFeature("RUUserScalePreferenceAPI")
local FFlagUIScaleEngineOptions = SharedFlags.FFlagUIScaleEngineOptions
local UIScaleOptions = require(CorePackages.Workspace.Packages.Responsive).UIScaleOptions

local defineFastFlag16 = game:DefineFastFlag("FramerateCapIOSOptions", false)

local Utility = require(RobloxGui.Modules.Settings.Utility)

local CoreUtility = require(RobloxGui.Modules.CoreUtility)

local PlayerPermissionsModule = require(RobloxGui.Modules.PlayerPermissionsModule)
local GetHasGuiHidingPermission = require(RobloxGui.Modules.Common.GetHasGuiHidingPermission)
local Theme = require(RobloxGui.Modules.Settings.Theme)
local Cryo = require(CorePackages.Packages.Cryo)
local GfxReset = require(script.Parent.Parent.GfxReset)
local Create = require(CorePackages.Workspace.Packages.AppCommonLib).Create
local ThrottleFunctionCall = require(CoreGui.RobloxGui.Modules.Settings.Pages.ShareGame.ThrottleFunctionCall)
local debounce = require(RobloxGui.Modules.Chrome.ChromeShared.Utility.debounce)
local SavedQualityFollower = require(RobloxGui.Modules.Settings.Pages.SavedQualityFollower)
local BuilderIcons = require(CorePackages.Packages.BuilderIcons)
local Signals = require(CorePackages.Packages.Signals)
local Migration = BuilderIcons.Migration

RobloxGui:WaitForChild("Modules"):WaitForChild("TenFootInterface")
RobloxGui:WaitForChild("Modules"):WaitForChild("Settings"):WaitForChild("SettingsHub")
local isEnabled = require(RobloxGui.Modules.TenFootInterface):IsEnabled()

local LocalPlayer = Players.LocalPlayer
local platform = UserInputService:GetPlatform()
local CachedPolicyService = require(CorePackages.Workspace.Packages.CachedPolicyService)
local default2 = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default

local VoiceVolumeControlsEligibility = require(CorePackages.Workspace.Packages.VoiceChatCore).VoiceVolumeControlsEligibility
local CrossExperienceVoice = require(CorePackages.Workspace.Packages.CrossExperienceVoice)
local default3 = CrossExperienceVoice.CrossExperienceVoiceManager.default

local UniversalAppPolicy = require(CorePackages.Workspace.Packages.UniversalAppPolicy)
local getAppFeaturePolicies = UniversalAppPolicy.getAppFeaturePolicies

local cameraDeviceName = RobloxTranslator:FormatByKey("Feature.SettingsHub.Video.SystemDefault")
local formatted2 = RobloxTranslator:FormatByKey("Feature.SettingsHub.Video.VideoCamera")

local result = require(CorePackages.Workspace.Packages.CoreScriptsInitializer).CoreLogger:new(script.Name)
game:DefineFastInt("RomarkStartWithGraphicQualityLevel", -1)
local romarkStartWithGraphicQualityLevel = game:GetFastInt("RomarkStartWithGraphicQualityLevel")

local flag = not CachedPolicyService:IsSubjectToChinaPolicies()

local isWindows = platform == Enum.Platform.Windows or platform == Enum.Platform.OSX or platform == Enum.Platform.UWP
local isIOS = platform == Enum.Platform.IOS or platform == Enum.Platform.Android

local v2 =
	if isInExperienceUIVREnabled then (isIOS or isWindows or isSpatial()) and flag else (isIOS or isWindows) and flag

local GetFIntVoiceChatDeviceChangeDebounceDelay = require(RobloxGui.Modules.Flags.GetFIntVoiceChatDeviceChangeDebounceDelay)
local GetFFlagVoiceChatUILogging = require(RobloxGui.Modules.Flags.GetFFlagVoiceChatUILogging)
local VoiceChatConstants = require(RobloxGui.Modules.VoiceChat.Constants)
local GetFFlagEnableUniveralVoiceToasts = require(RobloxGui.Modules.Flags.GetFFlagEnableUniveralVoiceToasts)

local GetFFlagEnableExplicitSettingsChangeAnalytics = require(RobloxGui.Modules.Settings.Flags.GetFFlagEnableExplicitSettingsChangeAnalytics)

local GetFFlagFixCyclicFullscreenIndexEvent = require(RobloxGui.Modules.Settings.Flags.GetFFlagFixCyclicFullscreenIndexEvent)
local defineFastFlag17 = game:DefineFastFlag("DisableFeedbackSoothsayerCheck", false)
local defineFastFlag18 = game:DefineFastFlag("UserShowGuiHideToggles", false)
local defineFastFlag19 = game:DefineFastFlag("UserFreecamGuiDestabilization", false)

local defineFastFlag20 = game:DefineFastFlag("FixDeveloperConsoleButtonSizeAndPositioning", false)
local defineFastFlag21 = game:DefineFastFlag("EnableTFFeedbackModeEntryCheck", false)

local defineFastFlag22 = game:DefineFastFlag("FeedbackEntryPointButtonSizeAdjustment2", false)

local defineFastFlag23 = game:DefineFastFlag("FeedbackEntryPointImprovedStrictnessCheck", false)
local GetFFlagEnableLocalesForExperienceLanguageSwitcher = require(RobloxGui.Modules.Settings.Flags.GetFFlagEnableLocalesForExperienceLanguageSwitcher)
local GetFFlagLazyInitiateExperienceLanguageSwitcher = require(RobloxGui.Modules.Settings.Flags.GetFFlagLazyInitiateExperienceLanguageSwitcher)
local ExperienceLanguageSwitcherInitializer = require(
	RobloxGui.Modules.Settings.Pages.GameSettingsRowInitializers.ExperienceLanguageSwitcherInitializer
)

local PlayerChoiceTranslationSettingInitializer = require(
	RobloxGui.Modules.Settings.Pages.GameSettingsRowInitializers.PlayerChoiceTranslationSettingInitializer
)

local defineFastFlag24 = game:DefineFastFlag("UpdateVisibilitySettingsCopy", false)
local defineFastFlag25 = game:DefineFastFlag("ExpChatDebounceRephraseIndexSelection", false)
local defineFastFlag26 = game:DefineFastFlag("EraseFPSFromDefaultSetting", false)

local function reportSettingsChangeForAnalytics(name, old_value, new_value, p)
	if
		not GetFFlagEnableExplicitSettingsChangeAnalytics()
		or old_value == new_value
		or old_value == nil
		or new_value == nil
	then
		return
	end

	local v = {
		universe_id = tostring(game.GameId),
		name = name,
		old_value = tostring(old_value),
		new_value = tostring(new_value),
		has_touch = UserInputService.TouchEnabled,
		has_mouse = UserInputService.MouseEnabled,
		has_gamepad = UserInputService.GamepadEnabled,
	}
	if p then
		v = Cryo.Dictionary.join(v, p)
	end

	RbxAnalyticsService:SetRBXEventStream(
		Constants.AnalyticsTargetName,
		Constants.AnalyticsInGameMenuName,
		Constants.AnalyticsExplicitSettingsChangeName,
		v
	)
end

local function reportSettingsForAnalytics()
	local v = ({})
	local isTouch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	if isTouch then
		v.camera_mode_touch = tostring(gameSettings.TouchCameraMovementMode)
	else
		v.camera_mode_desktop = tostring(gameSettings.ComputerCameraMovementMode)
	end

	if isTouch then
		v.movement_mode_touch = tostring(gameSettings.TouchMovementMode)
	else
		v.movement_mode_desktop = tostring(gameSettings.ComputerMovementMode)
	end

	if UserInputService.MouseEnabled then
		v.shift_lock_enabled = tostring(gameSettings.ControlMode == Enum.ControlMode.MouseLockSwitch)
	end

	if UserInputService.GamepadEnabled and gameSettings.IsUsingGamepadCameraSensitivity then
		local gamepadCameraSensitivity = gameSettings.GamepadCameraSensitivity
		local camera_sensitivity_gamepad = tonumber(string.format("%.2f", gamepadCameraSensitivity))
		v.camera_sensitivity_gamepad = tostring(camera_sensitivity_gamepad)
	end
	if UserInputService.MouseEnabled then
		local x = gameSettings.MouseSensitivityFirstPerson.X
		local camera_sensitivity_mouse = tonumber(string.format("%.2f", x))
		v.camera_sensitivity_mouse = tostring(camera_sensitivity_mouse)
	end

	v.camera_y_inverted = tostring(gameSettings.CameraYInverted)
	v.show_performance_stats = tostring(gameSettings.PerformanceStatsVisible)
	v.volume = tostring(math.floor(gameSettings.MasterVolume * 10 + 0.5))
	if FFlagVoiceVolumeControlsEnableVoiceChatVolumeSlider then
		v.voice_chat_volume = tostring(voiceChatVolumeToSlider(gameSettings.VoiceChatVolume)) -- inferred equivalent call
	end
	v.gfx_quality_level = tostring(settings().Rendering.QualityLevel)
	if gameBasicSettingsFramerateCap then
		v.framerate_cap = tostring(gameSettings.FramerateCap)
	end

	v.fullscreen_enabled = tostring(gameSettings:InFullScreen())
	v.microprofiler_enabled = tostring(gameSettings.OnScreenProfilerEnabled)
	v.microprofiler_webserver_enabled = tostring(gameSettings.MicroProfilerWebServerEnabled)

	v.reduced_motion = tostring(gameSettings.ReducedMotion)
	v.preferred_transparency = tostring(gameSettings.PreferredTransparency)
	v.preferred_text_size = tostring(gameSettings.PreferredTextSize)
	v.ui_navigation_key_bind_enabled = tostring(gameSettings.UiNavigationKeyBindEnabled)

	v.universeid = tostring(game.GameId)
	if GetFFlagEnablePlayerNamesEnabledSetting() then
		v.player_names_enabled = tostring(gameSettings.PlayerNamesEnabled)
	end
	RbxAnalyticsService:SetRBXEventStream(
		Constants.AnalyticsTargetName,
		Constants.AnalyticsInGameMenuName,
		Constants.AnalyticsSettingsChangeName,
		v
	)
end

game:DefineFastInt("V1MenuLanguageSelectionFeaturePerMillageRollout", 0)
game:DefineFastString("V1MenuLanguageSelectionFeatureForcedUserIds", "")
local defineFastFlag27 = game:DefineFastFlag("IGMEnableGFXReset", false)

local function getLastValueChangerFrame(newPage)
	local layoutOrder
	local valueChangerFrame
	for k, row in pairs(newPage:GetRows()) do
		local selectionFrame = row.SelectionFrame

		if not layoutOrder or layoutOrder <= selectionFrame.LayoutOrder then
			layoutOrder = selectionFrame.LayoutOrder
			valueChangerFrame = newPage:getValueChangerFrame(row.ValueChanger)
		end
	end

	return valueChangerFrame
end

local function getFirstValueChangerFrame(newPage)
	if not FFlagIEMTabFocusNav then
		return
	end

	local layoutOrder
	local valueChangerFrame
	for k, row in pairs(newPage:GetRows()) do
		local selectionFrame = row.SelectionFrame

		if not layoutOrder or layoutOrder > selectionFrame.LayoutOrder then
			layoutOrder = selectionFrame.LayoutOrder
			valueChangerFrame = newPage:getValueChangerFrame(row.ValueChanger)
		end
	end

	return valueChangerFrame
end

local function Initialize()
	if defineFastFlag27 then
		GfxReset.RunGfxReset()
	end

	local SettingsPageFactory = require(RobloxGui.Modules.Settings.SettingsPageFactory)
	local newPage = SettingsPageFactory:CreateNewPage()
	if GetFFlagLazyInitiateExperienceLanguageSwitcher() then
		newPage.LanguageSwitcherInitialized = false
	end

	local flag = false
	local set3 = {}
	local function onVRSettingsReady() -- 2 equivalent calls inferred from this helper
		local vrEnabled = VRService.VREnabled
		for guiObject, v in pairs(set3) do
			guiObject.Visible = not vrEnabled
		end
	end

	local function onVREnabled() -- 1 equivalent call inferred from this helper
		if VRService.VREnabled and flag then
			onVRSettingsReady() -- inferred equivalent call
		end
	end
	VRService:GetPropertyChangedSignal("VREnabled"):connect(onVREnabled)
	onVREnabled() -- inferred equivalent call

	local function createGraphicsOptions()
		local v = 1
		if not gameSettings:InFullScreen() then
			v = 2
		end

		newPage.FullscreenFrame, newPage.FullscreenLabel, newPage.FullscreenEnabler = Utility:AddNewRow(newPage, "Fullscreen", "Selector", {
			"On",
			"Off",
		}, v)
		newPage.FullscreenFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.FullScreenFrame

		set3[newPage.FullscreenFrame] = true

		newPage.FullscreenEnabler.IndexChanged:connect(function(p)
			local old_value = gameSettings:InFullScreen()
			if p == 1 then
				if not gameSettings:InFullScreen() then
					GuiService:ToggleFullscreen()
					if GetFFlagFixCyclicFullscreenIndexEvent() then
						if newPage.FullscreenEnabler.GetSelectedIndex() ~= 1 then
							newPage.FullscreenEnabler:SetSelectionIndex(1)
						end
					else
						newPage.FullscreenEnabler:SetSelectionIndex(1)
					end
				end
			elseif p == 2 and gameSettings:InFullScreen() then
				GuiService:ToggleFullscreen()
				if GetFFlagFixCyclicFullscreenIndexEvent() then
					if newPage.FullscreenEnabler.GetSelectedIndex() ~= 2 then
						newPage.FullscreenEnabler:SetSelectionIndex(2)
					end
				else
					newPage.FullscreenEnabler:SetSelectionIndex(2)
				end
			end

			spawn(function()
				if GetFFlagEnableExplicitSettingsChangeAnalytics() then
					reportSettingsChangeForAnalytics("fullscreen_enabled", old_value, gameSettings:InFullScreen())
				end
				reportSettingsForAnalytics()
			end)
		end)

		gameSettings.FullscreenChanged:connect(function(enabled)
			if enabled then
				if newPage.FullscreenEnabler:GetSelectedIndex() ~= 1 then
					newPage.FullscreenEnabler:SetSelectionIndex(1)
				end
			elseif newPage.FullscreenEnabler:GetSelectedIndex() ~= 2 then
				newPage.FullscreenEnabler:SetSelectionIndex(2)
			end

			RbxAnalyticsService:SetRBXEventStream(
				Constants.AnalyticsTargetName,
				Constants.AnalyticsInGameMenuName,
				Constants.AnalyticsFullscreenModeName,
				{ enabled = enabled }
			)
		end)

		local v3 = 1

		if gameSettings.SavedQualityLevel ~= Enum.SavedQualitySetting.Automatic then
			v3 = 2
		end

		newPage.GraphicsEnablerFrame, newPage.GraphicsEnablerLabel, newPage.GraphicsQualityEnabler = Utility:AddNewRow(newPage, "Graphics Mode", "Selector", {
			"Automatic",
			"Manual",
		}, v3)
		newPage.GraphicsEnablerFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.GraphicsEnablerFrame

		newPage.GraphicsQualityFrame, newPage.GraphicsQualityLabel, newPage.GraphicsQualitySlider = Utility:AddNewRow(
			newPage,
			"Graphics Quality",
			"Slider",
			10,
			1
		)

		newPage.GraphicsQualityFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.GraphicsQualityFrame
		newPage.GraphicsQualitySlider:SetMinStep(1)

		if gameBasicSettingsFramerateCap and not VRService.VREnabled then
			local v4 = Constants.FramerateCaps
			if defineFastFlag16 and platform == Enum.Platform.IOS then
				v4 = Constants.FramerateCapsIOS
			end

			local clone = table.clone(v4)
			local list = {
				if defineFastFlag26 then RobloxTranslator:FormatByKey("CoreScripts.InGameMenu.GameSettings.Default") else RobloxTranslator:FormatByKey(
					"Feature.SettingsHub.GameSettings.FramerateCapDefaultEntry",
					{
						Frames = gameSettings:GetDefaultFramerateCap(),
					}
				),
			}

			for k, frames in clone do
				table.insert(
					list,
					RobloxTranslator:FormatByKey("Feature.SettingsHub.GameSettings.FramerateEntry", {
						Frames = frames,
					})
				)
			end

			table.insert(clone, 1, -1)

			task.defer(function()
				newPage.FramerateCapFrame, newPage.FramerateCapLabel, newPage.FramerateCapMode = Utility:AddNewRow(
					newPage,
					RobloxTranslator:FormatByKey("Feature.SettingsHub.GameSettings.MaximumFramerate"),
					"DropDown",
					list,
					if defineFastFlag16 then table.find(clone, gameSettings.FramerateCap) or 1 else table.find(clone, gameSettings.FramerateCap),
					nil,
					RobloxTranslator:FormatByKey("Feature.SettingsHub.GameSettings.MaximumFramerate.Description")
				)
				newPage.FramerateCapFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.FramerateCap

				newPage.FramerateCapMode.IndexChanged:Connect(function(key)
					local framerateCap = gameSettings.FramerateCap
					gameSettings.FramerateCap = clone[key]

					if GetFFlagEnableExplicitSettingsChangeAnalytics() then
						reportSettingsChangeForAnalytics("framerate_cap", framerateCap, gameSettings.FramerateCap)
					end

					reportSettingsForAnalytics()
				end)
			end)
		end

		settings().Rendering.EnableFRM = true

		local savedQualityFollower = if defineFastFlag7
			then SavedQualityFollower.new(newPage.GraphicsQualityEnabler, newPage.GraphicsQualitySlider)
			else nil

		function SetGraphicsQuality(savedQualityLevel, graphicsQuality)
			if defineFastFlag7 and savedQualityFollower:isShowing() then
				return
			end
			if defineFastFlag27 then
				local temporaryOverride, qualityLevel = GfxReset.TemporaryOverride(savedQualityLevel)
				if temporaryOverride then
					settings().Rendering.QualityLevel = qualityLevel
					return
				end
			end

			local scaledSavedQualityLevel = savedQualityLevel / 10
			local qualityLevel = math.floor((settings().Rendering:GetMaxQualityLevel() - 1) * scaledSavedQualityLevel)
			if qualityLevel == 20 then
				qualityLevel = 21
			elseif savedQualityLevel == 1 then
				qualityLevel = 1
			elseif savedQualityLevel < 1 and not graphicsQuality then
				savedQualityLevel = 1
				qualityLevel = 1
			elseif qualityLevel > settings().Rendering:GetMaxQualityLevel() then
				qualityLevel = settings().Rendering:GetMaxQualityLevel() - 1
			end

			gameSettings.SavedQualityLevel = savedQualityLevel
			settings().Rendering.QualityLevel = qualityLevel
		end

		local function setGraphicsToAuto() -- 3 equivalent calls inferred from this helper
			newPage.GraphicsQualitySlider:SetZIndex(1)
			newPage.GraphicsQualityLabel.ZIndex = 1
			newPage.GraphicsQualitySlider:SetInteractable(false)

			SetGraphicsQuality(Enum.QualityLevel.Automatic.Value, true)
		end

		local function setGraphicsToManual(value)
			newPage.GraphicsQualitySlider:SetZIndex(2)
			newPage.GraphicsQualityLabel.ZIndex = 2
			newPage.GraphicsQualitySlider:SetInteractable(true)

			if newPage.GraphicsQualitySlider:GetValue() == value then
				SetGraphicsQuality(value)
			else
				newPage.GraphicsQualitySlider:SetValue(value)
			end
		end

		local valueChanged = false
		newPage.GraphicsQualitySlider.ValueChanged:connect(function(savedQualityLevel)
			SetGraphicsQuality(savedQualityLevel)
			if valueChanged == true and (not defineFastFlag7 or not savedQualityFollower:isShowing()) then
				reportSettingsForAnalytics()
			end
			valueChanged = true
		end)

		newPage.GraphicsQualityEnabler.IndexChanged:connect(function(value)
			local config = {
				Automatic = { Name = "Automatic", Value = 1 },
				Manual = { Name = "Manual", Value = 2 },
			}
			local name = config.Automatic.Name
			local name2 = config.Manual.Name
			if value == config.Automatic.Value then
				name = config.Manual.Name
				name2 = config.Automatic.Name
				setGraphicsToAuto() -- inferred equivalent call
			elseif value == config.Manual.Value then
				setGraphicsToManual(newPage.GraphicsQualitySlider:GetValue())
			end
			if not defineFastFlag7 or not savedQualityFollower:isShowing() then
				reportSettingsForAnalytics()
				reportSettingsChangeForAnalytics("gfx_mode", name, name2)
			end
		end)

		game.GraphicsQualityChangeRequest:Connect(function(flag)
			if gameSettings.SavedQualityLevel ~= Enum.SavedQualitySetting.Automatic then
				local value = newPage.GraphicsQualitySlider:GetValue()

				local value2 = if flag then value + 1 else value - 1

				newPage.GraphicsQualitySlider:SetValue(value2)
			end
		end)

		if romarkStartWithGraphicQualityLevel >= 0 then
			if romarkStartWithGraphicQualityLevel == 0 then
				newPage.GraphicsQualityEnabler:SetSelectionIndex(1)
				setGraphicsToAuto() -- inferred equivalent call
			else
				newPage.GraphicsQualityEnabler:SetSelectionIndex(2)
				setGraphicsToManual(romarkStartWithGraphicQualityLevel)
			end
		elseif gameSettings.SavedQualityLevel == Enum.SavedQualitySetting.Automatic then
			newPage.GraphicsQualitySlider:SetValue(5)
			setGraphicsToAuto() -- inferred equivalent call
		else
			local savedQualityLevel = tostring(gameSettings.SavedQualityLevel)
			local value = if dict[savedQualityLevel] then dict[savedQualityLevel] else 10

			SetGraphicsQuality(value)
			spawn(function()
				newPage.GraphicsQualitySlider:SetValue(value)
			end)
		end

		if defineFastFlag7 then
			gameSettings:GetPropertyChangedSignal("SavedQualityLevel"):Connect(function()
				savedQualityFollower:show(gameSettings.SavedQualityLevel)
			end)
		end
	end

	local function createReducedMotionOptions()
		local v = 2
		if gameSettings.ReducedMotion then
			v = 1
		end

		local formatted = RobloxTranslator:FormatByKey("Feature.Accessibility.Heading.ReducedMotion")
		local formatted3 = RobloxTranslator:FormatByKey("Feature.Accessibility.Description.ReducedMotion")
		local formatted4 = RobloxTranslator:FormatByKey("InGame.CommonUI.Label.On")
		local formatted5 = RobloxTranslator:FormatByKey("InGame.CommonUI.Label.Off")

		newPage.ReducedMotionFrame, newPage.ReducedMotionLabel, newPage.ReducedMotionMode = Utility:AddNewRow(
			newPage,
			formatted,
			"Selector",
			{ formatted4, formatted5 },
			v,
			nil,
			formatted3
		)
		newPage.ReducedMotionFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.ReducedMotionFrame

		newPage.ReducedMotionMode.IndexChanged:connect(function(p)
			local reducedMotion = gameSettings.ReducedMotion
			gameSettings.ReducedMotion = p == 1

			if GetFFlagEnableExplicitSettingsChangeAnalytics() then
				reportSettingsChangeForAnalytics("reduced_motion", reducedMotion, gameSettings.ReducedMotion)
			end
			reportSettingsForAnalytics()
		end)
	end

	local function createPlayerNamesEnabledOptions()
		local formatted
		if defineFastFlag24 then
			formatted = RobloxTranslator:FormatByKey("Feature.SettingsHub.GameSettings.PeoplesNames")
		elseif FFlagUpdatePeopleNamesSettingCopy then
			formatted = RobloxTranslator:FormatByKey("Feature.SettingsHub.GameSettings.PeopleNames")
		else
			formatted = RobloxTranslator:FormatByKey("Feature.SettingsHub.GameSettings.PlayerNames")
		end
		local formatted3
		if FFlagUpdatePeopleNamesSettingCopy then
			formatted3 = RobloxTranslator:FormatByKey("Feature.SettingsHub.GameSettings.PeopleNames.Description")
		end

		local function GetPlayerNamesEnabledStartIndex(): number
			if gameSettings.PlayerNamesEnabled then
				return 1
			end
			return 2
		end

		local v = if gameSettings.PlayerNamesEnabled then config4.On else config4.Off

		local formatted4
		if defineFastFlag24 then
			formatted4 = RobloxTranslator:FormatByKey("Feature.SettingsHub.Label.Show")
		else
			formatted4 = RobloxTranslator:FormatByKey("InGame.CommonUI.Label.On")
		end

		local formatted5
		if defineFastFlag24 then
			formatted5 = RobloxTranslator:FormatByKey("Feature.SettingsHub.Label.Hide")
		else
			formatted5 = RobloxTranslator:FormatByKey("InGame.CommonUI.Label.Off")
		end

		newPage.PlayerNamesEnabledFrame, newPage.playerNamesEnabledLabel, newPage.playerNamesEnabledMode = Utility:AddNewRow(newPage, formatted, "Selector", {
			formatted4,
			formatted5,
		}, v, nil, formatted3)

		newPage.PlayerNamesEnabledFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.PlayerNamesEnabledFrame

		newPage.playerNamesEnabledMode.IndexChanged:connect(function(p)
			local playerNamesEnabled = gameSettings.PlayerNamesEnabled
			gameSettings.PlayerNamesEnabled = p == 1

			reportSettingsChangeForAnalytics(
				"player_names_enabled",
				playerNamesEnabled,
				gameSettings.PlayerNamesEnabled
			)
			reportSettingsForAnalytics()
		end)
	end

	local function createPreferredTransparencyOptions()
		local v = 10 - math.clamp(math.floor(gameSettings.PreferredTransparency * 10 + 0.5), 0, 10)

		local formatted = RobloxTranslator:FormatByKey("Feature.Accessibility.Heading.PreferredTransparency")

		local formatted3 = RobloxTranslator:FormatByKey("Feature.Accessibility.Description.PreferredTransparency")

		local formatted4 = RobloxTranslator:FormatByKey("Feature.Accessibility.PreferredTransparency.Transparent")

		local formatted5 = RobloxTranslator:FormatByKey("Feature.Accessibility.PreferredTransparency.Opaque")

		newPage.PreferredTransparencyFrame, newPage.PreferredTransparencyLabel, newPage.PreferredTransparencySlider = Utility:AddNewRow(
			newPage,
			formatted,
			"Slider",
			10,
			v,
			nil,
			formatted3,
			formatted4,
			formatted5
		)
		newPage.PreferredTransparencyFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.PreferredTransparencyFrame

		newPage.PreferredTransparencySlider.ValueChanged:connect(function(preferredTransparency)
			preferredTransparency = (10 - math.clamp(math.floor(preferredTransparency), 0, 10)) / 10
			local preferredTransparency2 = gameSettings.PreferredTransparency
			gameSettings.PreferredTransparency = preferredTransparency

			if GetFFlagEnableExplicitSettingsChangeAnalytics() then
				reportSettingsChangeForAnalytics(
					"preferred_transparency",
					preferredTransparency2,
					gameSettings.PreferredTransparency
				)
			end
			reportSettingsForAnalytics()
		end)
	end

	local function createPreferredTextSizeOptions()
		local enumItems = Enum.PreferredTextSize:GetEnumItems()
		local v = gameSettings.PreferredTextSize.Value - 1

		local formatted = RobloxTranslator:FormatByKey("Feature.Accessibility.Heading.PreferredTextSize")

		local formatted3 = RobloxTranslator:FormatByKey("Feature.Accessibility.Description.PreferredTextSize")

		local formatted4 = RobloxTranslator:FormatByKey("Feature.Accessibility.PreferredTextSize.Default")

		local formatted5 = RobloxTranslator:FormatByKey("Feature.Accessibility.PreferredTextSize.Largest")

		newPage.PreferredTextSizeFrame, newPage.PreferredTextSizeLabel, newPage.PreferredTextSizeSlider = Utility:AddNewRow(
			newPage,
			formatted,
			"Slider",
			3,
			v,
			nil,
			formatted3,
			formatted4,
			formatted5
		)
		newPage.PreferredTextSizeFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.PreferredTextSizeFrame

		newPage.PreferredTextSizeSlider.ValueChanged:connect(function(x)
			local preferredTextSize = gameSettings.PreferredTextSize
			gameSettings.PreferredTextSize = enumItems[x + 1]
			if GetFFlagEnableExplicitSettingsChangeAnalytics() then
				reportSettingsChangeForAnalytics(
					"preferred_text_size",
					preferredTextSize,
					gameSettings.PreferredTextSize
				)
			end
			reportSettingsForAnalytics()
		end)
	end

	local lastMin
	local lastValue

	local function createUIScaleOptionsImpl()
		local autoUIScaleHundredths = GuiService:GetAutoUIScaleHundredths()
		local rawScreenScale = GuiService:GetRawScreenScale()
		local currentCamera = workspace.CurrentCamera
		if not currentCamera then
			return
		end
		local y = currentCamera.ViewportSize.Y

		local v = y * rawScreenScale * GuiService:GetEffectiveUIScaleHundredths() / 100

		local min = math.ceil(100 / rawScreenScale / 25) * 25
		local value = math.floor(v / (540 * rawScreenScale) * 4) / 4 * 100
		local max = math.round((value - min) / 25)

		if max <= 0 then
			lastMin = nil
			lastValue = nil
			if newPage.UIScaleModeFrame then
				newPage.UIScaleModeFrame:Destroy()
				newPage.UIScaleModeFrame = nil
			end
			if newPage.UIScaleFrame then
				newPage.UIScaleFrame:Destroy()
				newPage.UIScaleFrame = nil
			end
			return
		end

		if newPage.UIScaleModeFrame and min == lastMin and value == lastValue then
			return
		end
		lastMin = min
		lastValue = value

		if newPage.UIScaleModeFrame then
			newPage.UIScaleModeFrame:Destroy()
			newPage.UIScaleModeFrame = nil
		end
		if newPage.UIScaleFrame then
			newPage.UIScaleFrame:Destroy()
			newPage.UIScaleFrame = nil
		end

		local function indexToHundredths(x) -- 2 equivalent calls inferred from this helper
			return min + x * 25
		end
		local function hundredthsToIndex(x): number -- 2 equivalent calls inferred from this helper
			return math.clamp(math.round((x - min) / 25), 0, max)
		end

		local uiScaleMultiplierHundredths = UserGameSettings.UIScaleMultiplierHundredths
		local visible = uiScaleMultiplierHundredths ~= 0
		local v3 = if visible then 2 else 1
		local v4 = if visible then hundredthsToIndex(uiScaleMultiplierHundredths) else 0 -- inferred equivalent call

		local v5 = {
			modeTitle = "CoreScripts.InGameMenu.GameSettings.UIScaleMode",
			modeAuto = "CoreScripts.InGameMenu.GameSettings.UIScaleModeAuto",
			modeManual = "CoreScripts.InGameMenu.GameSettings.UIScaleModeManual",
			sliderTitle = "CoreScripts.InGameMenu.GameSettings.UIScale",
			smallest = "CoreScripts.InGameMenu.GameSettings.UIScaleSmallest",
			largest = "CoreScripts.InGameMenu.GameSettings.UIScaleLargest",
		}

		newPage.UIScaleModeFrame, newPage.UIScaleModeLabel, newPage.UIScaleModeSelector = Utility:AddNewRow(
			newPage,
			localization:Format("CoreScripts.InGameMenu.GameSettings.UIScaleMode"),
			"Selector",
			{
				localization:Format("CoreScripts.InGameMenu.GameSettings.UIScaleModeAuto"),
				localization:Format("CoreScripts.InGameMenu.GameSettings.UIScaleModeManual"),
			},
			v3
		)
		newPage.UIScaleModeFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.UIScaleModeFrame

		newPage.UIScaleFrame, newPage.UIScaleLabel, newPage.UIScaleSlider = Utility:AddNewRow(
			newPage,
			localization:Format("CoreScripts.InGameMenu.GameSettings.UIScale"),
			"Slider",
			max,
			v4,
			nil,
			nil,
			localization:Format("CoreScripts.InGameMenu.GameSettings.UIScaleSmallest"),
			localization:Format("CoreScripts.InGameMenu.GameSettings.UIScaleLargest")
		)
		newPage.UIScaleFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.UIScaleFrame
		newPage.UIScaleFrame.Visible = visible

		newPage.UIScaleModeSelector.IndexChanged:connect(function(p)
			local visible = p == 2
			newPage.UIScaleFrame.Visible = visible
			if visible then
				local uiScaleMultiplier = math.clamp(
					math.round(autoUIScaleHundredths / 25) * 25,
					min,
					indexToHundredths(max) -- inferred equivalent call
				)
				newPage.UIScaleSlider:SetValue(hundredthsToIndex(uiScaleMultiplier)) -- inferred equivalent call
				GuiService:SetUIScaleMultiplier(uiScaleMultiplier)
				reportSettingsChangeForAnalytics("ui_scale_mode", "auto", "manual")
			else
				GuiService:SetUIScaleMultiplier(0)
				reportSettingsChangeForAnalytics("ui_scale_mode", "manual", "auto")
			end
			reportSettingsForAnalytics()
		end)

		newPage.UIScaleSlider.ValueChanged:connect(function(p)
			local uiScaleMultiplierHundredths = UserGameSettings.UIScaleMultiplierHundredths
			local uiScaleMultiplier = indexToHundredths(p) -- inferred equivalent call

			GuiService:SetUIScaleMultiplier(uiScaleMultiplier)
			reportSettingsChangeForAnalytics("ui_scale_value", uiScaleMultiplierHundredths, uiScaleMultiplier)
			reportSettingsForAnalytics()
		end)
	end

	local function createUIScaleOptions() -- 3 equivalent calls inferred from this helper
		local success, result = pcall(createUIScaleOptionsImpl)
		if not success then
			warn("createUIScaleOptions failed: " .. tostring(result))
		end
	end

	local currentUiScaleOption
	local flag2 = false

	local function getUIScaleModeIndex(uiScaleOption): number -- 2 equivalent calls inferred from this helper
		return if uiScaleOption.savedHundredths ~= 0 then 2 else 1
	end

	local function refreshUIScaleRows()
		local uiScaleOption = UIScaleOptions.get(GuiService)

		if not newPage.UIScaleModeFrame or not uiScaleOption then
			return
		end
		if currentUiScaleOption and UIScaleOptions.equal(uiScaleOption, currentUiScaleOption) then
			return
		end
		currentUiScaleOption = uiScaleOption
		local uiScaleModeIndex = getUIScaleModeIndex(uiScaleOption) -- inferred equivalent call

		local selectedIndex = uiScaleOption.selectedIndex
		flag2 = true
		newPage.UIScaleFrame.Visible = uiScaleModeIndex == 2

		if newPage.UIScaleModeSelector:GetSelectedIndex() ~= uiScaleModeIndex then
			newPage.UIScaleModeSelector:SetSelectionIndex(uiScaleModeIndex)
		end
		newPage.UIScaleSlider:SetEnabledSteps(uiScaleOption.enabled)
		newPage.UIScaleSlider:SetValue(selectedIndex)
		flag2 = false
	end

	local function onUIScaleModeChanged(p)
		if flag2 or p ~= newPage.UIScaleModeSelector:GetSelectedIndex() then
			return
		end
		local flag = p == 2
		local uiScaleOption = UIScaleOptions.get(GuiService)
		local uiScaleMultiplier = if uiScaleOption then UIScaleOptions.valueForMode(uiScaleOption, flag) else nil
		if uiScaleMultiplier == nil then
			return
		end
		GuiService:SetUIScaleMultiplier(uiScaleMultiplier)
		reportSettingsChangeForAnalytics(
			"ui_scale_mode",
			flag and "auto" or "manual",
			flag and "manual" or "auto"
		)
		refreshUIScaleRows()
	end

	local function onUIScaleSliderChanged(p)
		if flag2 then
			return
		end
		local uiScaleOption = UIScaleOptions.get(GuiService)
		if not uiScaleOption then
			return
		end
		local uiScaleMultiplier = UIScaleOptions.valueFromSlider(
			p,
			newPage.UIScaleSlider:GetValue(),
			currentUiScaleOption,
			uiScaleOption
		)
		if uiScaleMultiplier then
			GuiService:SetUIScaleMultiplier(uiScaleMultiplier)
			reportSettingsChangeForAnalytics("ui_scale_value", uiScaleOption.savedHundredths, uiScaleMultiplier)
		end

		refreshUIScaleRows()
	end

	local function createUIScaleRows()
		local uiScaleOption = UIScaleOptions.get(GuiService)
		if not uiScaleOption then
			return
		end
		newPage.UIScaleModeFrame, newPage.UIScaleModeLabel, newPage.UIScaleModeSelector = Utility:AddNewRow(
			newPage,
			localization:Format("CoreScripts.InGameMenu.GameSettings.UIScaleMode"),
			"Selector",
			{
				localization:Format("CoreScripts.InGameMenu.GameSettings.UIScaleModeAuto"),
				localization:Format("CoreScripts.InGameMenu.GameSettings.UIScaleModeManual"),
			},
			getUIScaleModeIndex(uiScaleOption), -- inferred equivalent call
			nil,
			localization:Format("CoreScripts.InGameMenu.GameSettings.UIScaleModeDescription")
		)
		newPage.UIScaleModeFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.UIScaleEngineModeFrame
		newPage.UIScaleFrame, newPage.UIScaleLabel, newPage.UIScaleSlider = Utility:AddNewRow(
			newPage,
			localization:Format("CoreScripts.InGameMenu.GameSettings.UIScale"),
			"Slider",
			#uiScaleOption.values,
			uiScaleOption.selectedIndex,
			nil,
			localization:Format("CoreScripts.InGameMenu.GameSettings.UIScaleDescription"),
			localization:Format("CoreScripts.InGameMenu.GameSettings.UIScaleSmallest"),
			localization:Format("CoreScripts.InGameMenu.GameSettings.UIScaleLargest")
		)
		newPage.UIScaleFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.UIScaleEngineFrame
		newPage.UIScaleSlider:SetMinStep(1)

		newPage.UIScaleModeSelector.IndexChanged:Connect(onUIScaleModeChanged)
		newPage.UIScaleSlider.ValueChanged:connect(onUIScaleSliderChanged)

		refreshUIScaleRows()
	end

	local function createUiNavigationKeyBindOptions()
		local config = {
			On = 1,
			Off = 2,
		}
		local v = 2
		if gameSettings.UiNavigationKeyBindEnabled then
			v = 1
		end

		local formatted = RobloxTranslator:FormatByKey("Feature.Accessibility.Heading.UiNavigationKeyBind")

		local formatted3 = RobloxTranslator:FormatByKey("Feature.Accessibility.Description.UiNavigationKeyBind", {
			uiNavigationKey = UserInputService:GetStringForKeyCode(Enum.KeyCode.BackSlash),
		})
		local formatted4 = RobloxTranslator:FormatByKey("InGame.CommonUI.Label.On")
		local formatted5 = RobloxTranslator:FormatByKey("InGame.CommonUI.Label.Off")

		newPage.UiNavigationKeyBindEnabledFrame, newPage.UiNavigationKeyBindEnabledLabel, newPage.UiNavigationKeyBindEnabledMode = Utility:AddNewRow(
			newPage,
			formatted,
			"Selector",
			{ formatted4, formatted5 },
			v,
			nil,
			formatted3
		)
		newPage.UiNavigationKeyBindEnabledFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.UiNavigationKeyBindEnabledFrame

		newPage.UiNavigationKeyBindEnabledMode.IndexChanged:connect(function(p)
			local uiNavigationKeyBindEnabled = gameSettings.UiNavigationKeyBindEnabled
			gameSettings.UiNavigationKeyBindEnabled = p == 1

			if GetFFlagEnableExplicitSettingsChangeAnalytics() then
				reportSettingsChangeForAnalytics(
					"ui_navigation_key_bind_enabled",
					uiNavigationKeyBindEnabled,
					gameSettings.UiNavigationKeyBindEnabled
				)
			end
			reportSettingsForAnalytics()
		end)
		local function updateUiNavigationKeyBindVisibility()
			local keyboardEnabled = UserInputService.KeyboardEnabled
			if newPage.UiNavigationKeyBindEnabledFrame then
				newPage.UiNavigationKeyBindEnabledFrame.Visible = keyboardEnabled
				if keyboardEnabled then
					newPage.UiNavigationKeyBindEnabledMode:SetSelectionIndex(if gameSettings.UiNavigationKeyBindEnabled then 1 else 2)
				else
					newPage.UiNavigationKeyBindEnabledMode:SetSelectionIndex(2)
					gameSettings.UiNavigationKeyBindEnabled = false
				end
			end
		end

		local keyboardEnabled = UserInputService.KeyboardEnabled
		if newPage.UiNavigationKeyBindEnabledFrame then
			newPage.UiNavigationKeyBindEnabledFrame.Visible = keyboardEnabled
			if keyboardEnabled then
				newPage.UiNavigationKeyBindEnabledMode:SetSelectionIndex(
					gameSettings.UiNavigationKeyBindEnabled and config.On or config.Off
				)
			else
				newPage.UiNavigationKeyBindEnabledMode:SetSelectionIndex(config.Off)
				gameSettings.UiNavigationKeyBindEnabled = false
			end
		end

		UserInputService:GetPropertyChangedSignal("KeyboardEnabled"):Connect(function()
			local keyboardEnabled = UserInputService.KeyboardEnabled
			if newPage.UiNavigationKeyBindEnabledFrame then
				newPage.UiNavigationKeyBindEnabledFrame.Visible = keyboardEnabled
				if keyboardEnabled then
					newPage.UiNavigationKeyBindEnabledMode:SetSelectionIndex(
						gameSettings.UiNavigationKeyBindEnabled and config.On or config.Off
					)
				else
					newPage.UiNavigationKeyBindEnabledMode:SetSelectionIndex(config.Off)
					gameSettings.UiNavigationKeyBindEnabled = false
				end
			end
		end)
	end

	local function createPerformanceStatsOptions()
		newPage.PerformanceStatsFrame, newPage.PerformanceStatsLabel, newPage.PerformanceStatsMode, newPage.PerformanceStatsOverrideText = nil, nil, nil, nil

		function GetDesiredPerformanceStatsIndex(): number
			if gameSettings.PerformanceStatsVisible then
				return 1
			end
			return 2
		end

		local desiredPerformanceStatsIndex = GetDesiredPerformanceStatsIndex()

		newPage.PerformanceStatsFrame, newPage.PerformanceStatsLabel, newPage.PerformanceStatsMode = Utility:AddNewRow(
			newPage,
			"Performance Stats",
			"Selector",
			{ "On", "Off" },
			desiredPerformanceStatsIndex
		)
		newPage.PerformanceStatsFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.PerformanceStatsFrame

		newPage.PerformanceStatsOverrideText = Create("TextLabel")({
			Name = "PerformanceStatsLabel",
			Text = "Set by Developer",
			TextColor3 = Color3.new(1, 1, 1),
			Font = Theme.font(Enum.Font.SourceSans, "GameSettings"),
			FontSize = Theme.fontSize(Enum.FontSize.Size24, "GameSettings"),
			BackgroundTransparency = 1,
			Size = if defineFastFlag3 then UDim2.new(0.6, 0, 1, 0) else UDim2.new(0, 200, 1, 0),
			Position = if defineFastFlag3 then UDim2.new(1, 0, 0.5, 0) else UDim2.new(1, -350, 0, 0),
			AnchorPoint = if defineFastFlag3 then Vector2.new(1, 0.5) else nil,
			Visible = false,
			ZIndex = 2,
			Parent = newPage.PerformanceStatsFrame,
		})

		newPage.PerformanceStatsMode.IndexChanged:connect(function(p)
			local performanceStatsVisible
			if GetFFlagEnableExplicitSettingsChangeAnalytics() then
				performanceStatsVisible = gameSettings.PerformanceStatsVisible
			end

			if p == 1 then
				gameSettings.PerformanceStatsVisible = true
			else
				gameSettings.PerformanceStatsVisible = false
			end

			if GetFFlagEnableExplicitSettingsChangeAnalytics() then
				reportSettingsChangeForAnalytics(
					"show_performance_stats",
					performanceStatsVisible,
					gameSettings.PerformanceStatsVisible
				)
			end
			reportSettingsForAnalytics()
		end)

		gameSettings.PerformanceStatsVisibleChanged:connect(function()
			local desiredPerformanceStatsIndex = GetDesiredPerformanceStatsIndex()
			if desiredPerformanceStatsIndex ~= newPage.PerformanceStatsMode.CurrentIndex then
				newPage.PerformanceStatsMode:SetSelectionIndex(desiredPerformanceStatsIndex)
			end
		end)
	end

	local function createWebServerInformationRow()
		newPage.InformationFrame, newPage.InformationLabel, newPage.InformationTextBox = Utility:AddNewRow(
			newPage,
			"MicroProfiler Information",
			"TextBox",
			nil,
			nil,
			5,
			nil,
			nil,
			nil,
			if defineFastFlag5 then false else nil
		)
		newPage.InformationFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.InformationFrame

		newPage.InformationFrame.Position = UDim2.new(0.5, 0, 0.5, 0)

		if TouchEnabled then
			newPage.InformationText = Create("TextLabel")({
				Name = "InformationLabel",
				Text = "Information Loading",
				Font = Theme.font(Enum.Font.SourceSans),
				FontSize = Theme.fontSize(Enum.FontSize.Size18),
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 800, 1, 0),
				Position = UDim2.new(0, 5, 0, 0),
				Visible = true,
				ZIndex = 2,
				Parent = newPage.InformationFrame,
			})
		else
			newPage.InformationText = Create("TextLabel")({
				Name = "InformationLabel",
				Text = "Information Loading",
				Font = Theme.font(Enum.Font.SourceSans),
				FontSize = Theme.fontSize(Enum.FontSize.Size14),
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 800, 1, 0),
				Position = UDim2.new(1, -650, 0, 20),
				Visible = true,
				ZIndex = 2,
				Parent = newPage.InformationFrame,
			})
		end

		return newPage.InformationFrame, newPage.InformationText
	end

	local function createMicroProfilerOptions()
		newPage.MicroProfilerFrame, newPage.MicroProfilerLabel, newPage.MicroProfilerMode, newPage.MicroProfilerOverrideText = nil, nil, nil, nil

		local function tryContentLabel(): boolean -- 2 equivalent calls inferred from this helper
			local microProfilerWebServerPort = gameSettings.MicroProfilerWebServerPort
			if microProfilerWebServerPort ~= 0 then
				newPage.InformationFrame, newPage.InformationText = createWebServerInformationRow()
				newPage.InformationText.Text = gameSettings.MicroProfilerWebServerIP .. microProfilerWebServerPort
				return true
			end
			return false
		end

		local function setMicroProfilerIndex(microProfilerIndex)
			local function hideContentLabel() -- 2 equivalent calls inferred from this helper
				gameSettings.MicroProfilerWebServerEnabled = false

				if newPage.InformationFrame or newPage.InformationText then
					newPage.InformationFrame.Visible = false
					newPage.InformationFrame.Parent = nil
					newPage.InformationText.Parent = nil
					newPage.InformationFrame = nil
					newPage.InformationText = nil
				end
			end

			local microprofiler_type
			local enabled
			local enabled2

			if isIOS then
				if GetFFlagEnableExplicitSettingsChangeAnalytics() then
					microprofiler_type = "webserver"
					enabled = gameSettings.MicroProfilerWebServerEnabled
				end

				if microProfilerIndex == 1 then
					gameSettings.MicroProfilerWebServerEnabled = true

					local count = 30
					while count >= 1 and not tryContentLabel() do -- inferred equivalent call
						count -= 1
						wait(0.1)
					end

					if count <= 0 then
						newPage.MicroProfilerMode:SetSelectionIndex(2)
						hideContentLabel() -- inferred equivalent call
					end
				else
					hideContentLabel() -- inferred equivalent call
				end

				if GetFFlagEnableExplicitSettingsChangeAnalytics() then
					enabled2 = gameSettings.MicroProfilerWebServerEnabled
				end
			elseif isWindows or isInExperienceUIVREnabled and isSpatial() then
				if GetFFlagEnableExplicitSettingsChangeAnalytics() then
					microprofiler_type = "regular"
					enabled = gameSettings.OnScreenProfilerEnabled
				end

				gameSettings.OnScreenProfilerEnabled = microProfilerIndex == 1

				if GetFFlagEnableExplicitSettingsChangeAnalytics() then
					enabled2 = gameSettings.OnScreenProfilerEnabled
				end
			end

			RbxAnalyticsService:ReportCounter("MicroprofilerSettingsPressed")

			if GetFFlagEnableExplicitSettingsChangeAnalytics() then
				reportSettingsChangeForAnalytics("microprofiler_enabled", enabled, enabled2, {
					microprofiler_type = microprofiler_type,
				})
			end
			reportSettingsForAnalytics()
		end

		local function GetDesiredWebServerIndex(): number -- 1 equivalent call inferred from this helper
			if isIOS then
				if gameSettings.MicroProfilerWebServerEnabled then
					return 1
				end
				return 2
			end
			if isWindows or isInExperienceUIVREnabled and isSpatial() then
				if gameSettings.OnScreenProfilerEnabled then
					return 1
				end
				return 2
			end

			return 2
		end

		local desiredWebServerIndex = GetDesiredWebServerIndex() -- inferred equivalent call

		local formatted = RobloxTranslator:FormatByKey("Feature.SettingsHub.GameSettings.MicroProfiler")

		newPage.MicroProfilerFrame, newPage.MicroProfilerLabel, newPage.MicroProfilerMode = Utility:AddNewRow(
			newPage,
			formatted,
			"Selector",
			{ "On", "Off" },
			desiredWebServerIndex
		)
		newPage.MicroProfilerFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.MicroProfilerFrame
		tryContentLabel() -- inferred equivalent call

		local flag = false

		gameSettings:GetPropertyChangedSignal("OnScreenProfilerEnabled"):Connect(function()
			flag = true

			if gameSettings.OnScreenProfilerEnabled then
				newPage.MicroProfilerMode:SetSelectionIndex(1)
			else
				newPage.MicroProfilerMode:SetSelectionIndex(2)
			end
		end)

		local function onIndexChanged(...)
			if flag then
				flag = false
			else
				setMicroProfilerIndex(...)
			end
		end

		newPage.MicroProfilerMode.IndexChanged:connect(onIndexChanged)
	end

	local function createCameraModeOptions(touchEnabled)
		newPage.ShiftLockFrame, newPage.ShiftLockLabel, newPage.ShiftLockMode, newPage.ShiftLockOverrideText = nil, nil, nil, nil
		local v = 2
		if gameSettings.ControlMode == Enum.ControlMode.MouseLockSwitch then
			v = 1
		end

		newPage.ShiftLockFrame, newPage.ShiftLockLabel, newPage.ShiftLockMode = Utility:AddNewRow(
			newPage,
			"Shift Lock Switch",
			"Selector",
			{ "On", "Off" },
			v
		)
		newPage.ShiftLockFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.ShiftLockFrame

		set3[newPage.ShiftLockFrame] = true

		newPage.ShiftLockOverrideText = Create("TextLabel")({
			Name = "ShiftLockOverrideLabel",
			Text = "Set by Developer",
			TextColor3 = Color3.new(1, 1, 1),
			Font = Theme.font(Enum.Font.SourceSans, "GameSettings"),
			FontSize = Theme.fontSize(Enum.FontSize.Size24, "GameSettings"),
			BackgroundTransparency = 1,
			Size = if defineFastFlag3 then UDim2.new(0.6, 0, 1, 0) else UDim2.new(0, 200, 1, 0),
			Position = if defineFastFlag3 then UDim2.new(1, 0, 0.5, 0) else UDim2.new(1, -350, 0, 0),
			AnchorPoint = if defineFastFlag3 then Vector2.new(1, 0.5) else nil,
			Visible = false,
			ZIndex = 2,
			Parent = newPage.ShiftLockFrame,
		})

		newPage.ShiftLockMode.IndexChanged:connect(function(p)
			local isMouseLockSwitch
			if GetFFlagEnableExplicitSettingsChangeAnalytics() then
				isMouseLockSwitch = gameSettings.ControlMode == Enum.ControlMode.MouseLockSwitch
			end

			if p == 1 then
				gameSettings.ControlMode = Enum.ControlMode.MouseLockSwitch
			else
				gameSettings.ControlMode = Enum.ControlMode.Classic
			end

			if GetFFlagEnableExplicitSettingsChangeAnalytics() then
				reportSettingsChangeForAnalytics(
					"shift_lock_enabled",
					isMouseLockSwitch,
					gameSettings.ControlMode == Enum.ControlMode.MouseLockSwitch
				)
			end
			reportSettingsForAnalytics()
		end)

		local function setShiftLockSelectorVisible(shiftLockSelectorVisible: boolean) -- 1 equivalent call inferred from this helper
			local devEnableMouseLock = shiftLockSelectorVisible and LocalPlayer.DevEnableMouseLock
			if newPage.ShiftLockMode then
				newPage.ShiftLockMode.SelectorFrame.Visible = devEnableMouseLock
				newPage.ShiftLockMode:SetInteractable(devEnableMouseLock)
			end
		end

		local function applyDevOverrideShiftLockSelector() -- 3 equivalent calls inferred from this helper
			local visible = not LocalPlayer.DevEnableMouseLock
			if newPage.ShiftLockOverrideText then
				newPage.ShiftLockOverrideText.Visible = visible
				setShiftLockSelectorVisible(not visible) -- inferred equivalent call
			end
		end

		local function updateShiftLockVisibility() -- 3 equivalent calls inferred from this helper
			local keyboardEnabled = UserInputService.MouseEnabled and UserInputService.KeyboardEnabled
			if newPage.ShiftLockFrame then
				newPage.ShiftLockFrame.Visible = keyboardEnabled
			end
			applyDevOverrideShiftLockSelector() -- inferred equivalent call
		end

		updateShiftLockVisibility() -- inferred equivalent call

		UserInputService:GetPropertyChangedSignal("MouseEnabled"):Connect(function()
			updateShiftLockVisibility() -- inferred equivalent call
		end)

		UserInputService:GetPropertyChangedSignal("KeyboardEnabled"):Connect(function()
			updateShiftLockVisibility() -- inferred equivalent call
		end)

		function cameraModeIsUserChoice(): boolean
			local isTouch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
			if isTouch then
				return LocalPlayer.DevTouchCameraMode == Enum.DevTouchCameraMovementMode.UserChoice
			end
			return LocalPlayer.DevComputerCameraMode == Enum.DevComputerCameraMovementMode.UserChoice
		end

		function setCameraModeVisible(cameraModeVisible)
			if newPage.CameraMode then
				newPage.CameraMode.SelectorFrame.Visible = cameraModeVisible
				newPage.CameraMode:SetInteractable(cameraModeVisible)
				newPage.CameraModeOverrideText.Visible = not cameraModeVisible
			end
		end

		local result = CoreUtility.waitForChildOfClass(LocalPlayer, "PlayerScripts")

		local entries = {}
		local new_values = {}

		local function updateCurrentCameraMovementIndex(key)
			local new_value
			local success = pcall(function()
				new_value = new_values[entries[key]]
			end)
			if not success or new_value == nil then
				return false
			end

			local v
			local cameraMovementMode

			local isTouch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
			if isTouch then
				if GetFFlagEnableExplicitSettingsChangeAnalytics() then
					cameraMovementMode = gameSettings.TouchCameraMovementMode.Value
				end

				v = gameSettings.TouchCameraMovementMode.Value ~= new_value
				gameSettings.TouchCameraMovementMode = new_value
			else
				if GetFFlagEnableExplicitSettingsChangeAnalytics() then
					cameraMovementMode = gameSettings.ComputerCameraMovementMode.Value
				end

				v = gameSettings.ComputerCameraMovementMode.Value ~= new_value
				gameSettings.ComputerCameraMovementMode = new_value
			end

			if GetFFlagEnableExplicitSettingsChangeAnalytics() and v then
				reportSettingsChangeForAnalytics("camera_mode", cameraMovementMode, new_value)
			end

			return v
		end

		local function updateCameraMovementModes()
			local cameraMovementModes = {}

			if result then
				local isTouch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
				if isTouch then
					cameraMovementModes = result:GetRegisteredTouchCameraMovementModes()
				else
					cameraMovementModes = result:GetRegisteredComputerCameraMovementModes()
				end
			end

			entries = {}
			new_values = {}

			if #cameraMovementModes <= 0 then
				setCameraModeVisible(false)
				return
			end

			for i = 1, #cameraMovementModes do
				local cameraMovementMode = cameraMovementModes[i]
				local entry = cameraMovementMode.Name
				if entry == "Default" then
					local isTouch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
					if isTouch then
						entry = config.DEFAULT_FOLLOW
					else
						entry = config.DEFAULT_CLASSIC
					end
				end

				entries[#entries + 1] = entry
				new_values[entry] = cameraMovementMode.Value
			end

			if newPage.CameraMode then
				newPage.CameraMode:UpdateOptions(entries)
			end

			local isTouch = UserInputService.PreferredInput == Enum.PreferredInput.Touch

			local cameraMovementMode
			if isTouch then
				cameraMovementMode = gameSettings.TouchCameraMovementMode.Value
			else
				cameraMovementMode = gameSettings.ComputerCameraMovementMode.Value
			end

			if cameraMovementMode > -1 then
				if
					isTouch
					or gameSettings.ComputerCameraMovementMode ~= Enum.ComputerCameraMovementMode.CameraToggle
				then
					cameraMovementMode += 1
				end
				updateCurrentCameraMovementIndex(cameraMovementMode)
				newPage.CameraMode:SetSelectionIndex(cameraMovementMode)
			end
			setCameraModeVisible(cameraModeIsUserChoice())
		end

		newPage.CameraModeFrame, newPage.CameraModeLabel, newPage.CameraMode = Utility:AddNewRow(
			newPage,
			"Camera Mode",
			"Selector",
			entries,
			1
		)
		newPage.CameraModeFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.CameraModeFrame

		set3[newPage.CameraMode] = true

		newPage.CameraModeOverrideText = Create("TextLabel")({
			Name = "CameraDevOverrideLabel",
			Text = "Set by Developer",
			TextColor3 = Color3.new(1, 1, 1),
			Font = Theme.font(Enum.Font.SourceSans, "GameSettings"),
			FontSize = Theme.fontSize(Enum.FontSize.Size24, "GameSettings"),
			BackgroundTransparency = 1,
			Size = UDim2.new(0.6, 0, 1, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			Visible = false,
			ZIndex = 2,
			Parent = newPage.CameraModeFrame,
		})

		if result then
			result.TouchCameraMovementModeRegistered:connect(function(x)
				if UserInputService.TouchEnabled then
					updateCameraMovementModes()
				end
			end)

			result.ComputerCameraMovementModeRegistered:connect(function(x)
				if UserInputService.MouseEnabled then
					updateCameraMovementModes()
				end
			end)
		end

		UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
			updateCameraMovementModes()
		end)

		local indexChanged = false
		newPage.CameraMode.IndexChanged:connect(function(p)
			if updateCurrentCameraMovementIndex(p) then
				if indexChanged then
					reportSettingsForAnalytics()
				end
				indexChanged = true
			end
		end)

		updateCameraMovementModes()

		local flag = false
		local function createVROption()
			if not flag then
				flag = true

				local new_values = if gameSettings.VREnabled
					then { "On", "Off (restart pending)" }
					else { "On (restart pending)", "Off" }

				newPage.VREnabledFrame, newPage.VREnabledLabel, newPage.VREnabledSelector = Utility:AddNewRow(
					newPage,
					"VR",
					"Selector",
					new_values,
					if gameSettings.VREnabled then 1 else 2
				)
				newPage.VREnabledFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.VREnabledFrame

				newPage.VREnabledSelector.IndexChanged:connect(function(key)
					local config = {
						On = { Name = "On", Value = 1 },
						Off = { Name = "Off", Value = 2 },
					}
					local isValue = key == config.On.Value
					if gameSettings.VREnabled ~= isValue then
						gameSettings.VREnabled = isValue
						local new_value = new_values[config.On.Value]
						local new_value2 = new_values[key]
						if new_value2 == new_values[config.On.Value] then
							new_value = new_values[config.Off.Value]
						end
						reportSettingsChangeForAnalytics("vr_mode", new_value, new_value2)
					end
				end)
			end
		end

		local function onVREnabledChanged() -- 1 equivalent call inferred from this helper
			if VRService.VREnabled then
				gameSettings.HasEverUsedVR = true
				createVROption()
			elseif gameSettings.HasEverUsedVR then
				createVROption()
			end
		end
		if GetFFlagAlwaysShowVRToggle() and getAppFeaturePolicies().getIsLinkedVRModeAvailable() then
			createVROption()
		else
			onVREnabledChanged() -- inferred equivalent call

			VRService:GetPropertyChangedSignal("VREnabled"):connect(onVREnabledChanged)
		end

		local movementModes = {}
		local byMovementMode = {}
		local movementModes2 = {}
		local displayNames = {}

		local function fn(flag: boolean) end

		local function setMovementModeVisible(isUserChoice) -- 7 equivalent calls inferred from this helper
			if newPage.MovementMode then
				local v = isUserChoice and #movementModes > 0
				newPage.MovementMode.SelectorFrame.Visible = v
				newPage.MovementMode:SetInteractable(v)
				newPage.MovementModeOverrideText.Visible = not v
			end
		end

		if touchEnabled then
			local v3 = {}

			local result2 = CoreUtility.waitForChildOfClass(LocalPlayer, "PlayerScripts")

			local function getDisplayName(name) -- 1 equivalent call inferred from this helper
				local displayName = name

				if name == "Default" then
					local isTouch = UserInputService.PreferredInput == Enum.PreferredInput.Touch

					if isTouch then
						displayName = RobloxTranslator:FormatByKey(Constants.MovementModeDynamicThumbstickKey)
					else
						displayName = config3.DEFAULT_KEYBOARD
					end
				elseif name == "KeyboardMouse" then
					displayName = "Keyboard + Mouse"
				elseif name == "ClickToMove" then
					local isTouch = UserInputService.PreferredInput == Enum.PreferredInput.Touch

					displayName = if isTouch then config3.TAP_TO_MOVE else config3.CLICK_TO_MOVE
				elseif name == "DynamicThumbstick" then
					displayName = "Dynamic Thumbstick"
				elseif name == "Thumbstick" then
					displayName = formatted
				end

				return displayName
			end

			newPage.MovementModeFrame, newPage.MovementModeLabel, newPage.MovementMode = Utility:AddNewRow(
				newPage,
				"Movement Mode",
				"Selector",
				v3,
				1
			)
			newPage.MovementModeFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.MovementModeFrame

			set3[newPage.MovementMode] = true

			newPage.MovementModeOverrideText = Create("TextLabel")({
				Name = "MovementDevOverrideLabel",
				Text = "Set by Developer",
				TextColor3 = Color3.new(1, 1, 1),
				Font = Theme.font(Enum.Font.SourceSans, "GameSettings"),
				FontSize = Theme.fontSize(Enum.FontSize.Size24, "GameSettings"),
				BackgroundTransparency = 1,
				Size = UDim2.new(0.6, 0, 1, 0),
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				Visible = false,
				ZIndex = 2,
				Parent = newPage.MovementModeFrame,
			})

			local function setMovementMode(movementMode)
				local movementMode2
				if movementMode.EnumType == Enum.TouchMovementMode then
					if GetFFlagEnableExplicitSettingsChangeAnalytics() then
						movementMode2 = gameSettings.TouchMovementMode
					end
					gameSettings.TouchMovementMode = movementMode
				else
					if GetFFlagEnableExplicitSettingsChangeAnalytics() then
						movementMode2 = gameSettings.ComputerMovementMode
					end
					gameSettings.ComputerMovementMode = movementMode
				end
				if GetFFlagEnableExplicitSettingsChangeAnalytics() then
					reportSettingsChangeForAnalytics("movement_mode", movementMode2, movementMode)
				end
			end
			fn = function(flag: boolean)
				local isUserChoice
				if flag then
					isUserChoice = LocalPlayer.DevTouchMovementMode == Enum.DevTouchMovementMode.UserChoice
				else
					isUserChoice = LocalPlayer.DevComputerMovementMode == Enum.DevComputerMovementMode.UserChoice
				end
				setMovementModeVisible(isUserChoice) -- inferred equivalent call

				if newPage.MovementModeOverrideText then
					newPage.MovementModeOverrideText.Visible = not isUserChoice
				end
			end
			local function updateMovementModes()
				local isTouch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
				if result2 then
					if isTouch then
						movementModes = result2:GetRegisteredTouchMovementModes()
					else
						movementModes = result2:GetRegisteredComputerMovementModes()
					end
				end
				byMovementMode = {}
				movementModes2 = {}
				displayNames = {}
				if #movementModes <= 0 then
					setMovementModeVisible(false) -- inferred equivalent call
					return
				end
				setMovementModeVisible(true) -- inferred equivalent call
				for k, movementMode in movementModes do
					movementModes2[k] = movementMode
					displayNames[k] = getDisplayName(movementMode.Name) -- inferred equivalent call
					byMovementMode[movementMode] = k
				end

				if newPage.MovementMode then
					newPage.MovementMode:UpdateOptions(displayNames)
				end

				local movementMode
				if isTouch then
					movementMode = gameSettings.TouchMovementMode
				else
					movementMode = gameSettings.ComputerMovementMode
				end

				if movementMode then
					setMovementMode(movementMode)
					newPage.MovementMode:SetSelectionIndex(byMovementMode[movementMode])
				end
				fn(isTouch)
			end

			updateMovementModes()

			if result2 then
				result2.TouchMovementModeRegistered:connect(function(x)
					if UserInputService.TouchEnabled then
						updateMovementModes()
					end
				end)

				result2.ComputerMovementModeRegistered:connect(function(x)
					if UserInputService.MouseEnabled then
						updateMovementModes()
					end
				end)
			end

			UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
				updateMovementModes()
			end)

			newPage.MovementMode.IndexChanged:connect(function(key)
				setMovementMode(movementModes2[key])
				reportSettingsForAnalytics()
			end)
		end

		local isTouch = UserInputService.PreferredInput == Enum.PreferredInput.Touch

		local isUserChoice
		if isTouch then
			isUserChoice = LocalPlayer.DevTouchCameraMode == Enum.DevTouchCameraMovementMode.UserChoice
		else
			isUserChoice = LocalPlayer.DevComputerCameraMode == Enum.DevComputerCameraMovementMode.UserChoice
		end

		if isUserChoice then
			newPage.CameraModeOverrideText.Visible = false
			setCameraModeVisible(true)
		else
			newPage.CameraModeOverrideText.Visible = true
			setCameraModeVisible(false)
		end

		local isUserChoice2
		if isTouch then
			isUserChoice2 = LocalPlayer.DevTouchMovementMode == Enum.DevTouchMovementMode.UserChoice
		else
			isUserChoice2 = LocalPlayer.DevComputerMovementMode == Enum.DevComputerMovementMode.UserChoice
		end

		if newPage.MovementModeOverrideText then
			if isUserChoice2 then
				newPage.MovementModeOverrideText.Visible = false
				setMovementModeVisible(true) -- inferred equivalent call
			else
				newPage.MovementModeOverrideText.Visible = true
				setMovementModeVisible(false) -- inferred equivalent call
			end
		end

		applyDevOverrideShiftLockSelector() -- inferred equivalent call

		local function updateUserSettingsMenu(kind: string)
			if kind == "DevEnableMouseLock" then
				applyDevOverrideShiftLockSelector() -- inferred equivalent call
			elseif kind == "DevComputerCameraMode" then
				local isUserChoice = LocalPlayer.DevComputerCameraMode == Enum.DevComputerCameraMovementMode.UserChoice
				setCameraModeVisible(isUserChoice)
				newPage.CameraModeOverrideText.Visible = not isUserChoice
			elseif kind == "DevComputerMovementMode" then
				if fn ~= nil then
					fn(false)
				else
					local isUserChoice = LocalPlayer.DevComputerMovementMode == Enum.DevComputerMovementMode.UserChoice
					setMovementModeVisible(isUserChoice) -- inferred equivalent call
					if newPage.MovementModeOverrideText then
						newPage.MovementModeOverrideText.Visible = not isUserChoice
					end
				end
			elseif kind == "DevTouchMovementMode" then
				if fn ~= nil then
					fn(true)
				else
					local isUserChoice = LocalPlayer.DevTouchMovementMode == Enum.DevTouchMovementMode.UserChoice
					setMovementModeVisible(isUserChoice) -- inferred equivalent call
					if newPage.MovementModeOverrideText then
						newPage.MovementModeOverrideText.Visible = not isUserChoice
					end
				end
			elseif kind == "DevTouchCameraMode" then
				local isUserChoice = LocalPlayer.DevTouchCameraMode == Enum.DevTouchCameraMovementMode.UserChoice
				setCameraModeVisible(isUserChoice)
				newPage.CameraModeOverrideText.Visible = not isUserChoice
			end
		end

		LocalPlayer.Changed:connect(function(key)
			if set2[key] then
				updateUserSettingsMenu(key)
			end
			if set[key] then
				updateUserSettingsMenu(key)
			end
		end)
	end

	local function createFeedbackModeOptions()
		local url = Url.ROLES_URL .. "v1/users/authenticated/roles"
		local internal = HttpService:RequestInternal({
			Url = url,
			Method = "GET",
		})

		local function rolesCheckCallback(flag)
			if flag then
				if
					not defineFastFlag23
					and game:GetEngineFeature("ExperienceStateCaptureMinMemEnabled")
					and not newPage.FeedbackEntryPointEnabled
				then
					return
				end

				local function onToggleFeedbackMode()
					if
						defineFastFlag23
						and game:GetEngineFeature("ExperienceStateCaptureMinMemEnabled")
						and not newPage.FeedbackEntryPointEnabled
					then
						return
					end

					newPage.HubRef:PopMenu(false, true)
					if game:GetEngineFeature("SafetyServiceCaptureModeReportProp") then
						SafetyService.IsCaptureModeForReport = false
					end
					if ExperienceStateCaptureService ~= nil then
						ExperienceStateCaptureService:ToggleCaptureMode()
					end
					reportSettingsChangeForAnalytics("translation_feedback", "", "pressed")
				end

				local styledButton, toggleFeedbackModeText

				if defineFastFlag22 then
					styledButton, toggleFeedbackModeText = Utility:MakeStyledButton(
						"toggleFeedbackModeButton",
						robloxTranslatorText,
						UDim2.new(1, 0, 1, -20),
						onToggleFeedbackMode,
						newPage
					)

					styledButton.Size = UDim2.new(0.6, 0, 0, 40)
				else
					styledButton, toggleFeedbackModeText = Utility:MakeStyledButton(
						"toggleFeedbackModeButton",
						robloxTranslatorText,
						UDim2.new(0, 300, 1, -20),
						onToggleFeedbackMode,
						newPage
					)
					styledButton.Size = UDim2.new(0, 300, 0, 30)
				end
				styledButton.Position = UDim2.new(0.4, 0, 0.5, 0)
				styledButton.AnchorPoint = Vector2.new(0, 0.5)

				styledButton.ZIndex = 2
				styledButton.Selectable = true
				toggleFeedbackModeText.ZIndex = 2

				if game:GetEngineFeature("ExperienceStateCaptureMinMemEnabled") then
					newPage.toggleFeedbackModeButton = styledButton
					newPage.toggleFeedbackModeText = toggleFeedbackModeText
				end

				if defineFastFlag22 then
					local newRowObject = Utility:AddNewRowObject(
						newPage,
						RobloxTranslator:FormatByKey("CoreScripts.Feedback.EntryPoint.OptionText"),
						styledButton,
						nil,
						true
					)
					newRowObject.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.FeedbackModeButton
				else
					local newRowObject = Utility:AddNewRowObject(
						newPage,
						RobloxTranslator:FormatByKey("CoreScripts.Feedback.EntryPoint.OptionText"),
						styledButton
					)
					newRowObject.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.FeedbackModeButton
				end
			end
		end

		if defineFastFlag17 then
			rolesCheckCallback(true)
		else
			internal:Start(function(flag, p)
				local flag3 = false
				local success = false
				local v

				if not flag then
					v = "Roles Api Request: Connection error"
				elseif p.StatusCode == 401 then
					v = "Roles Api Request: Unauthorized"
				elseif p.StatusCode < 200 or p.StatusCode >= 400 then
					v = "Roles Api Status code: " .. p.StatusCode
				else
					success, v = pcall(function()
						local decoded = HttpService:JSONDecode(p.Body)

						for k, role in pairs(decoded.roles) do
							if role == "Soothsayer" then
								flag3 = true
							end
						end
					end)
				end
				if not success then
					result:warning(
						"Feedback Mode initialization api call failed with url: " .. url
							.. " and with error message: " .. v
					)
				end

				rolesCheckCallback(flag3)
			end)
		end
	end

	local function createTranslationOptions()
		local foundKey = 1
		local selectionIndex = 1
		local flag = false

		local languageCode
		local localeCode
		local localeId = Players.LocalPlayer.LocaleId
		local languageCode2

		local languageCode3
		local languageCodes = {}
		local languageCodesByName = {}
		local dict = {}
		local languageCodesById = {}

		local currentLanguages = {}

		local url = Url.LOCALE_URL
			.. string.format("v1/locales?displayValueLocale=%s", Players.LocalPlayer.LocaleId:gsub("-", "_"))
		local internal = HttpService:RequestInternal({
			Url = url,
			Method = "GET",
		})

		local url2 = Url.GAME_INTERNATIONALIZATION_URL .. string.format("v1/source-language/games/%d", game.GameId)
		local httpServiceInternal = HttpService:RequestInternal({
			Url = url2,
			Method = "GET",
		})

		local url3 = Url.GAME_INTERNATIONALIZATION_URL
			.. string.format("v1/supported-languages/games/%d/in-experience-language-selection", game.GameId)
		local internal2 = HttpService:RequestInternal({
			Url = url3,
			Method = "GET",
		})

		local url4 = Url.GAME_INTERNATIONALIZATION_URL
			.. string.format("v1/user-localization-settings/universe/%d", game.GameId)
		local internal3 = HttpService:RequestInternal({
			Url = url4,
			Method = "GET",
		})

		local function userExperienceLanguageSettingsCallback(success, userId) -- 1 equivalent call inferred from this helper
			if not success then
				if userId == nil then
					userId = "Execution path did not set earliest error to non-nil value."
				end

				result:warning(
					"GameSettings language selector initialization failed to get all required information; defaulting to player locale and disabling language selection toggle. Earliest error message: "
						.. userId
				)

				newPage.LanguageSelectorFrame, newPage.LanguageSelectorLabel, newPage.LanguageSelectorMode = Utility:AddNewRow(
					newPage,
					RobloxTranslator:FormatByKey("Feature.SettingsHub.LanguageSelection.SettingLabel"),
					"DropDown",
					{ text },
					1
				)
				newPage.LanguageSelectorMode:SetInteractable(false)
				newPage.LanguageSelectorFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.LanguageSelectorFrame
			else
				local flag3 = false

				table.insert(
					currentLanguages,
					dict[languageCode].languageName .. " (Original)"
				)

				for k, languageCode4 in pairs(languageCodes) do
					if languageCode4 == languageCode3 then
						flag3 = true
					end

					if languageCode4 ~= languageCode then
						table.insert(currentLanguages, dict[languageCode4].languageName)
					end
				end

				if flag3 == true then
					for k, currentLanguage in pairs(currentLanguages) do
						if k ~= 1 and languageCodesByName[currentLanguage] == languageCode3 then
							foundKey = k
							selectionIndex = k
						end
					end
				end

				newPage.LanguageSelectorFrame, newPage.LanguageSelectorLabel, newPage.LanguageSelectorMode = Utility:AddNewRow(
					newPage,
					RobloxTranslator:FormatByKey("Feature.SettingsHub.LanguageSelection.SettingLabel"),
					"DropDown",
					currentLanguages,
					foundKey
				)
				newPage.LanguageSelectorFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.LanguageSelectorFrame

				if foundKey == 1 then
					LocalPlayer:SetExperienceSettingsLocaleId(localeCode)
				else
					local languageCode4 = languageCodesByName[currentLanguages[foundKey]]
					LocalPlayer:SetExperienceSettingsLocaleId(dict[languageCode4].localeCode)
				end

				newPage.LanguageSelectorMode.CurrentLanguage = newPage.LanguageSelectorMode.DropDownFrame.DropDownFrameTextLabel.Text

				local function toggleTranslation(key)
					newPage.LanguageSelectorMode:SetInteractable(false)

					local id
					if key == 1 then
						id = dict[languageCode].id
					else
						id = dict[languageCodesByName[currentLanguages[key]]].id
					end

					local currentLanguage = newPage.LanguageSelectorMode.CurrentLanguage
					local currentLanguage2 = currentLanguages[key]
					if currentLanguage ~= currentLanguage2 then
						newPage.LanguageSelectorMode.CurrentLanguage = currentLanguage2
						reportSettingsChangeForAnalytics("experience_language", currentLanguage, currentLanguage2)
					end

					local value = {
						settingValue = {
							settingType = "LanguageFamily",
							settingTargetId = id,
						},
					}

					local url = Url.GAME_INTERNATIONALIZATION_URL
						.. string.format("v1/user-localization-settings/universe/%d", game.GameId)
					local internal = HttpService:RequestInternal({
						Url = url,
						Method = "POST",
						Headers = { ["Content-Type"] = "application/json" },
						Body = HttpService:JSONEncode(value),
					})

					local function callback(flag4, text) -- 2 equivalent calls inferred from this helper
						if flag4 then
							selectionIndex = key
							if key == 1 then
								LocalPlayer:SetExperienceSettingsLocaleId(localeCode)
							else
								local languageCode = languageCodesByName[currentLanguages[key]]
								LocalPlayer:SetExperienceSettingsLocaleId(
									dict[languageCode].localeCode
								)
							end
						else
							result:warning(
								"Request to update user experience language status failed, keeping language toggle disabled for the remainder of the session. Error: "
									.. text
							)

							flag = true
							newPage.LanguageSelectorMode:SetSelectionIndex(selectionIndex)
						end

						newPage.LanguageSelectorMode:SetInteractable(true)
					end

					if RunService:IsStudio() then
						callback(true) -- inferred equivalent call
					elseif flag then
						flag = false
						callback(true) -- inferred equivalent call
					else
						internal:Start(function(flag, p)
							local flag4 = false
							local text
							if not flag then
								text = "User Experience Language Settings Update Request: Connection error"
							elseif p.StatusCode == 401 then
								text = "User Experience Language Settings Update Request: Unauthorized"
							elseif p.StatusCode < 200 or p.StatusCode >= 400 then
								text = "User Experience Language Settings Update Request Status Code: " .. p.StatusCode
							else
								result:info(
									"User Experience Language Settings Update Request succeeded with code: "
										.. p.StatusCode
								)
								flag4 = true
							end
							if not flag4 then
								result:warning(
									"GameSettings language selector toggle: Failed to update user experience language status from GameInternationalization API for "
										.. url .. " with error message: " .. text
								)
							end
							callback(flag4, text)
						end)
					end
				end

				newPage.LanguageSelectorMode.IndexChanged:connect(toggleTranslation)
			end
		end

		local function experienceSupportedLanguagesCallback(flag, p) -- 2 equivalent calls inferred from this helper
			if flag then
				internal3:Start(function(flag, p)
					local success = false
					local v

					if not flag then
						v = "User Experience Language Setting Request: Connection error"
					elseif p.StatusCode == 401 then
						v = "User Experience Language Setting Request: Unauthorized"
					elseif p.StatusCode < 200 or p.StatusCode >= 400 then
						v = "User Experience Language Setting Request Status code: " .. p.StatusCode
					else
						success, v = pcall(function()
							local decoded = HttpService:JSONDecode(p.Body)
							local userUniverseLocalizationSettingValue = decoded.userUniverseLocalizationSettingValue
							if userUniverseLocalizationSettingValue == nil then
								languageCode3 = languageCode2
								return
							end

							if userUniverseLocalizationSettingValue.settingType == "SourceOrTranslation" then
								if userUniverseLocalizationSettingValue.settingTargetId == 1 then
									languageCode3 = languageCode
								else
									languageCode3 = languageCode2
								end
							end

							if userUniverseLocalizationSettingValue.settingType == "LanguageFamily" then
								if languageCodesById[userUniverseLocalizationSettingValue.settingTargetId] == nil then
									languageCode3 = languageCode2
								else
									languageCode3 = languageCodesById[userUniverseLocalizationSettingValue.settingTargetId]
								end
							end
						end)
					end
					if not success then
						result:warning(
							"GameSettings language selector initialization: Failed to get response from GameInternationalization API for "
								.. url4 .. " with error message: " .. v
						)
					end
					userExperienceLanguageSettingsCallback(success, v)
				end)
			else
				userExperienceLanguageSettingsCallback(false, p) -- inferred equivalent call
			end
		end

		local function experienceSourceLanguageCallback(p, p2) -- 2 equivalent calls inferred from this helper
			if p then
				internal2:Start(function(flag, p3)
					local success = false
					local v

					if not flag then
						v = "Experience Supported Language Request: Connection error"
					elseif p3.StatusCode == 401 then
						v = "Experience Supported Language Request: Unauthorized"
					elseif p3.StatusCode < 200 or p3.StatusCode >= 400 then
						v = "Experience Supported Language Request Status code: " .. p3.StatusCode
					else
						success, v = pcall(function()
							local decoded = HttpService:JSONDecode(p3.Body)

							for k, v in pairs(decoded.data) do
								languageCodes[k] = v.languageCode
							end
						end)
					end

					if not success then
						result:warning(
							"GameSettings language selector initialization: Failed to get response from Localization API for "
								.. url3 .. " with error message: " .. v
						)
					end

					if p2 == nil then
						p2 = v
					end

					experienceSupportedLanguagesCallback(success and p, p2) -- inferred equivalent call
				end)
			else
				experienceSupportedLanguagesCallback(false, p2) -- inferred equivalent call
			end
		end

		local function localeCodeToLanguageCodeMappingCallback(success, p) -- 1 equivalent call inferred from this helper
			if success then
				httpServiceInternal:Start(function(flag, p2)
					local success2 = false
					local v

					if not flag then
						v = "Experience Source Language Request: Connection error"
					elseif p2.StatusCode == 401 then
						v = "Experience Source Language Request: Unauthorized"
					elseif p2.StatusCode < 200 or p2.StatusCode >= 400 then
						v = "Experience Source Language Status code: " .. p2.StatusCode
					else
						success2, v = pcall(function()
							local decoded = HttpService:JSONDecode(p2.Body)

							languageCode = decoded.languageCode
							localeCode = dict[languageCode].localeCode
						end)
					end
					if not success2 then
						result:warning(
							"GameSettings language selector initialization: Failed to get response from GameInternationalization API for "
								.. url2 .. " with error message: " .. v
						)
					end

					if p == nil then
						p = v
					end

					experienceSourceLanguageCallback(success2 and success, p) -- inferred equivalent call
				end)
			else
				experienceSourceLanguageCallback(nil, p) -- inferred equivalent call
			end
		end

		internal:Start(function(flag, p)
			local success = false
			local v

			if not flag then
				v = "Locale Code to Language Code Mapping Request: Connection error"
			elseif p.StatusCode == 401 then
				v = "Locale Code to Language Code Mapping Request: Unauthorized"
			elseif p.StatusCode < 200 or p.StatusCode >= 400 then
				v = "Locale Code to Language Code Mapping Request Status code: " .. p.StatusCode
			else
				success, v = pcall(function()
					local decoded = HttpService:JSONDecode(p.Body)

					for k, v in pairs(decoded.data) do
						local languageCode = v.locale.language.languageCode
						local locale = v.locale.locale
						local name = v.locale.language.name
						local id = v.locale.language.id
						dict[languageCode] = {
							localeCode = locale,
							languageName = name,
							id = id,
						}

						languageCodesById[id] = languageCode
						languageCodesByName[name] = languageCode

						if v.locale.locale == localeId:gsub("-", "_") then
							languageCode2 = v.locale.language.languageCode
						end
					end
				end)
			end
			if not success then
				result:warning(
					"GameSettings language selector initialization: Failed to get response from Localization API for "
						.. url .. " with error message: " .. v
				)
			end

			localeCodeToLanguageCodeMappingCallback(success, v) -- inferred equivalent call
		end)
	end

	local function getChatTranslationLayerData(fStringChatTranslationLayerName)
		local chatTranslationLayerData = {
			ChatTranslationEnabled = false,
			ChatTranslationToggleEnabled = false,
		}

		if not fStringChatTranslationLayerName or fStringChatTranslationLayerName == "" then
			return chatTranslationLayerData
		end

		if fStringChatTranslationLayerName == "override" then
			chatTranslationLayerData.ChatTranslationEnabled = true
			return chatTranslationLayerData
		end

		if GetFFlagChatTranslationWaitForIXP() then
			IXPServiceWrapper:WaitForInitialization()
		end

		local success, result = pcall(function()
			return IXPServiceWrapper:GetLayerData(fStringChatTranslationLayerName)
		end)

		if success then
			if GetFFlagChatTranslationNewDefaults() then
				chatTranslationLayerData.ChatTranslationEnabled = result.ChatTranslationEnabled or true
				chatTranslationLayerData.ChatTranslationToggleEnabled = result.ChatTranslationToggleEnabled or false
			else
				chatTranslationLayerData.ChatTranslationEnabled = result.chatTranslationEnabled or false
				chatTranslationLayerData.ChatTranslationToggleEnabled = result.chatTranslationToggleEnabled or false
			end
		end

		return chatTranslationLayerData
	end

	local function createVolumeOptions()
		local rounded = math.floor(gameSettings.MasterVolume * 10)

		newPage.VolumeFrame, newPage.VolumeLabel, newPage.VolumeSlider = Utility:AddNewRow(
			newPage,
			if FFlagRenameVolumeToMainVolume then RobloxTranslator:FormatByKey("CoreScripts.InGameMenu.GameSettings.MainVolume") else "Volume",
			"Slider",
			10,
			rounded
		)
		newPage.VolumeFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.VolumeFrame

		local volumeChangeSound = Instance.new("Sound", game:GetService("CoreGui").RobloxGui.Sounds)
		volumeChangeSound.Name = "VolumeChangeSound"
		volumeChangeSound.SoundId = "rbxasset://sounds/uuhhh.mp3"

		newPage.VolumeSlider.ValueChanged:connect(function(x)
			local old_value
			if GetFFlagEnableExplicitSettingsChangeAnalytics() then
				old_value = math.floor(gameSettings.MasterVolume * 10 + 0.5)
			end

			local v = x / 10
			volumeChangeSound.Volume = v
			volumeChangeSound:Play()
			gameSettings.MasterVolume = v

			if GetFFlagEnableExplicitSettingsChangeAnalytics() then
				reportSettingsChangeForAnalytics("volume", old_value, math.floor(gameSettings.MasterVolume * 10 + 0.5))
			end
			reportSettingsForAnalytics()
		end)
	end

	local function createPartyVoiceVolumeOptions()
		local rounded = math.floor(gameSettings.PartyVoiceVolume * 10)

		newPage.PartyVoiceVolumeFrame, newPage.PartyVoiceVolumeLabel, newPage.PartyVoiceVolumeSlider = Utility:AddNewRow(
			newPage,
			"Party Voice Volume",
			"Slider",
			10,
			rounded
		)
		newPage.PartyVoiceVolumeFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.PartyVoiceVolumeFrame

		if GetFFlagEnablePartyVoiceVolumeOnlyWhenInEligibleParty() then
			newPage.PartyVoiceVolumeFrame.Visible = default3.hasExperienceStarted
			default3.ExperienceJoined.Event:Connect(function()
				newPage.PartyVoiceVolumeFrame.Visible = true
			end)
			default3.ExperienceLeft.Event:Connect(function()
				newPage.PartyVoiceVolumeFrame.Visible = false
			end)
		end

		newPage.PartyVoiceVolumeSlider.ValueChanged:connect(function(x)
			local old_value
			if GetFFlagEnableExplicitSettingsChangeAnalytics() then
				old_value = if rounded ~= nil then math.floor(rounded * 10 + 0.5) else 0
			end

			gameSettings.PartyVoiceVolume = x / 10

			if GetFFlagEnableExplicitSettingsChangeAnalytics() then
				reportSettingsChangeForAnalytics("party_voice_volume", old_value, math.floor(x * 10 + 0.5))
			end
			reportSettingsForAnalytics()
		end)
	end

	local function createCallVolumeOptions()
		if FriendsCallingService == nil or GetFriendsCallingStore == nil then
			return
		end
		local friendsCallingStore = GetFriendsCallingStore(false)

		local lastNew = 10

		newPage.CallVolumeFrame, _, newPage.CallVolumeSlider = Utility:AddNewRow(
			newPage,
			"Call Volume",
			"Slider",
			10,
			lastNew
		)
		newPage.CallVolumeFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.CallVolumeFrame
		newPage.CallVolumeFrame.Visible = false

		local callId
		newPage.CallVolumeDisposeEffect = Signals.createEffect(function(p)
			local call = friendsCallingStore.getCall(p)
			local call2 = if call and call.phase == Enum.FriendsCallingPhase.Active then call else nil
			newPage.CallVolumeFrame.Visible = call2 ~= nil

			if call2 and call2.callId ~= callId then
				callId = call2.callId
				lastNew = math.floor(call2.volume * 10 + 0.5)
				newPage.CallVolumeSlider:SetValue(lastNew)
			end
		end)

		newPage.CallVolumeSlider.ValueChanged:connect(function(new)
			if new == lastNew then
				return
			end
			local old = lastNew
			lastNew = new
			FriendsCallingService:SetVolume(new / 10)
			if FFlagFriendsCallingDebugTraceLua and logFriendsCallingTelemetry ~= nil then
				logFriendsCallingTelemetry(
					FriendsCallingTelemetrySurface.GameSettings,
					FriendsCallingTelemetryEvent.UserSetVolumeSlider,
					FriendsCallingTelemetryEventType.UserAction,
					callId,
					{
						new = new,
						old = old,
					}
				)
			end

			reportSettingsChangeForAnalytics("call_volume", old, new)
			reportSettingsForAnalytics()
		end)
	end

	local function createVoiceChatVolumeOptions()
		local result2 = voiceChatVolumeToSlider(gameSettings.VoiceChatVolume) -- inferred equivalent call
		local success, result3 = pcall(function()
			return localization:Format("CoreScripts.InGameMenu.GameSettings.VoiceChatVolume")
		end)
		if not success then
			result3 = "Voice Chat Volume"
			result:debug(
				"[GameSettings] createVoiceChatVolumeOptions failed to get translation for Voice Chat Volume label, using placeholder text instead"
			)
		end

		newPage.VoiceChatVolumeFrame, newPage.VoiceChatVolumeLabel, newPage.VoiceChatVolumeSlider = Utility:AddNewRow(newPage, result3, "Slider", 10, result2)
		newPage.VoiceChatVolumeFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.VoiceChatVolumeFrame
		newPage.VoiceChatVolumeFrame.Visible = false

		if defineFastFlag14 then
			local function updateVoiceChatVolumeSliderInteractable(p: number?)
				local v = if p ~= nil then p == 0 else gameSettings.MasterVolume == 0

				if v then
					newPage.VoiceChatVolumeSlider:SetZIndex(1)
					newPage.VoiceChatVolumeLabel.ZIndex = 1
					newPage.VoiceChatVolumeSlider:SetInteractable(false)
				else
					newPage.VoiceChatVolumeSlider:SetZIndex(2)
					newPage.VoiceChatVolumeLabel.ZIndex = 2
					newPage.VoiceChatVolumeSlider:SetInteractable(true)
				end
			end

			updateVoiceChatVolumeSliderInteractable()
			newPage.VolumeSlider.ValueChanged:connect(updateVoiceChatVolumeSliderInteractable)
		end

		newPage.VoiceChatVolumeSlider.ValueChanged:connect(function(p)
			local old_value
			if GetFFlagEnableExplicitSettingsChangeAnalytics() then
				old_value = voiceChatVolumeToSlider(gameSettings.VoiceChatVolume) -- inferred equivalent call
			end

			gameSettings.VoiceChatVolume = voiceChatVolumeFromSlider(p) -- inferred equivalent call
			if
				FFlagVoiceVolumeControlsEnableNotAudibleVoiceChatVolumeToast
				and newPage.maxVoiceChatVolumeDuringSession ~= nil
			then
				newPage.maxVoiceChatVolumeDuringSession = math.max(
					newPage.maxVoiceChatVolumeDuringSession,
					gameSettings.VoiceChatVolume
				)
			end

			if GetFFlagEnableExplicitSettingsChangeAnalytics() then
				reportSettingsChangeForAnalytics(
					"voice_chat_volume",
					old_value,
					voiceChatVolumeToSlider(gameSettings.VoiceChatVolume) -- inferred equivalent call
				)
			end
			reportSettingsForAnalytics()
		end)
	end

	local function createHapticsToggle()
		local v = if gameSettings.HapticStrength == 0 then 1 else 2

		local formatted
		if getAppFeaturePolicies().getShouldUseVibrationInsteadOfHaptics() then
			formatted = localization:Format("CoreScripts.InGameMenu.Vibration")
		else
			formatted = "Haptics"
		end

		newPage.HapticsFrame, _, newPage.HapticsSelector = Utility:AddNewRow(
			newPage,
			formatted,
			"Selector",
			{ "Off", "On" },
			v
		)
		newPage.HapticsFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.HapticsFrame

		newPage.HapticsSelector.IndexChanged:connect(function(p)
			local hapticStrength = gameSettings.HapticStrength

			if p == 2 then
				gameSettings.HapticStrength = 1
			else
				gameSettings.HapticStrength = 0
			end

			if GetFFlagEnableExplicitSettingsChangeAnalytics() then
				reportSettingsChangeForAnalytics("haptics_toggle", hapticStrength, gameSettings.HapticStrength)
			end
			reportSettingsForAnalytics()
		end)
	end

	local function createCameraInvertedOptions()
		local v = 1
		local success = pcall(function()
			if gameSettings.CameraYInverted == true then
				v = 2
			end
		end)

		if success == false then
			return
		end

		newPage.CameraInvertedFrame, _, newPage.CameraInvertedSelector = Utility:AddNewRow(newPage, "Camera Inverted", "Selector", {
			"Off",
			"On",
		}, v)
		newPage.CameraInvertedFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.CameraInvertedFrame
		set3[newPage.CameraInvertedFrame] = true

		newPage.CameraInvertedSelector.IndexChanged:connect(function(p)
			local cameraYInverted
			if GetFFlagEnableExplicitSettingsChangeAnalytics() then
				cameraYInverted = gameSettings.CameraYInverted
			end

			if p == 2 then
				gameSettings.CameraYInverted = true
			else
				gameSettings.CameraYInverted = false
			end

			if GetFFlagEnableExplicitSettingsChangeAnalytics() then
				reportSettingsChangeForAnalytics("camera_y_inverted", cameraYInverted, gameSettings.CameraYInverted)
			end
			reportSettingsForAnalytics()
		end)
	end

	local function setCameraSensitivity(gamepadCameraSensitivity)
		local sensitivity_type
		local v
		if UserInputService.GamepadEnabled and gameSettings.IsUsingGamepadCameraSensitivity then
			if GetFFlagEnableExplicitSettingsChangeAnalytics() then
				sensitivity_type = "gamepad"
				v = gameSettings.GamepadCameraSensitivity
			end
			gameSettings.GamepadCameraSensitivity = gamepadCameraSensitivity
		end
		if UserInputService.MouseEnabled then
			if GetFFlagEnableExplicitSettingsChangeAnalytics() then
				sensitivity_type = "mouse"
				v = gameSettings.MouseSensitivityFirstPerson.X
			end

			local vector2 = Vector2.new(gamepadCameraSensitivity, gamepadCameraSensitivity)
			gameSettings.MouseSensitivityFirstPerson = vector2
			gameSettings.MouseSensitivityThirdPerson = vector2
		end

		if
			GetFFlagEnableExplicitSettingsChangeAnalytics()
			and typeof(v) == "number"
			and typeof(gamepadCameraSensitivity) == "number"
		then
			reportSettingsChangeForAnalytics(
				"camera_sensitivity",
				tonumber(string.format("%.2f", v)),
				tonumber(string.format("%.2f", gamepadCameraSensitivity)),
				{ sensitivity_type = sensitivity_type }
			)
		end
		reportSettingsForAnalytics()
	end

	local function createMouseOptions()
		local function translateEngineMouseSensitivityToGui(x): number -- 3 equivalent calls inferred from this helper
			local v = x <= 1 and math.floor((x - 0.2) / 0.16 + 0.5) or math.floor((x + 2) / 0.6 + 0.5)
			return if x <= 0.2 then 0 else v
		end

		local function translateGuiMouseSensitivityToEngine(x) -- 1 equivalent call inferred from this helper
			local v = x <= 5 and 0.16 * x + 0.2 or 0.6 * x - 2
			return if v <= 0.2 then 0.2 else v
		end

		local result = translateEngineMouseSensitivityToGui(gameSettings.MouseSensitivity) -- inferred equivalent call

		local flag = true
		local x = tostring(gameSettings.MouseSensitivityFirstPerson.X)

		newPage.MouseAdvancedFrame, newPage.MouseAdvancedLabel, newPage.MouseAdvancedEntry = Utility:AddNewRow(
			newPage,
			"Camera Sensitivity",
			"Slider",
			10,
			result
		)
		newPage.MouseAdvancedFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.MouseAdvancedFrame
		set3[newPage.MouseAdvancedFrame] = true

		newPage.MouseAdvancedEntry.SliderFrame.Size = UDim2.new(
			newPage.MouseAdvancedEntry.SliderFrame.Size.X.Scale,
			newPage.MouseAdvancedEntry.SliderFrame.Size.X.Offset - 60 - 20,
			newPage.MouseAdvancedEntry.SliderFrame.Size.Y.Scale,
			newPage.MouseAdvancedEntry.SliderFrame.Size.Y.Offset - 6
		)
		newPage.MouseAdvancedEntry.SliderFrame.Position = UDim2.new(
			newPage.MouseAdvancedEntry.SliderFrame.Position.X.Scale,
			newPage.MouseAdvancedEntry.SliderFrame.Position.X.Offset - 60 - 20,
			newPage.MouseAdvancedEntry.SliderFrame.Position.Y.Scale,
			newPage.MouseAdvancedEntry.SliderFrame.Position.Y.Offset
		)
		newPage.MouseAdvancedLabel.ZIndex = 2
		newPage.MouseAdvancedEntry:SetInteractable(true)

		local textBox = Create("TextBox")({
			Name = "CameraSensitivityTextBox",
			TextColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(0.8, 0.8, 0.8),
			BackgroundColor3 = Color3.new(0.2, 0.2, 0.2),
			Font = Theme.font(Enum.Font.SourceSans),
			TextSize = Theme.textSize(18),
			Size = UDim2.new(0, 60, 0.8, 0),
			Position = UDim2.new(1, 10, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			ZIndex = 3,
			Selectable = false,
			Parent = newPage.MouseAdvancedEntry.SliderFrame,
			BorderSizePixel = 0,
		})

		Create("UICorner")({
			CornerRadius = Theme.DefaultCornerRadius,
			Parent = textBox,
		})

		local function setMouseSensitivityText(mouseSensitivityText) -- 2 equivalent calls inferred from this helper
			mouseSensitivityText = math.floor(mouseSensitivityText * 1000 + 0.5) / 1000
			local text = string.format("%.3f", mouseSensitivityText)

			textBox.Text = tostring(tonumber(text))
		end

		setMouseSensitivityText(gameSettings.MouseSensitivityFirstPerson.X) -- inferred equivalent call

		newPage.MouseAdvancedEntry:SetValue(
			translateEngineMouseSensitivityToGui(gameSettings.MouseSensitivityFirstPerson.X) -- inferred equivalent call
		)

		function clampMouseSensitivity(p)
			if p < 0 then
				p = -p
			end

			if p > 100 then
				p = 100
			elseif p < 0.001 then
				p = 0.001
			end

			return p
		end

		function setMouseSensitivity(p, mouseAdvancedEntry)
			if not flag then
				return
			end

			setCameraSensitivity(p)

			flag = false

			if mouseAdvancedEntry ~= newPage.MouseAdvancedEntry then
				newPage.MouseAdvancedEntry:SetValue(translateEngineMouseSensitivityToGui(p)) -- inferred equivalent call
			end

			setMouseSensitivityText(p) -- inferred equivalent call

			flag = true
		end

		textBox.FocusLost:connect(function()
			newPage.MouseAdvancedEntry:SetInteractable(true)

			local number = tonumber((string.match(textBox.Text, "([%d%.]+)")))

			if number then
				setMouseSensitivity(clampMouseSensitivity(number), textBox)
			else
				setMouseSensitivity(gameSettings.MouseSensitivityFirstPerson.X, textBox)
			end
		end)

		textBox.Focused:connect(function()
			newPage.MouseAdvancedEntry:SetInteractable(false)
		end)

		newPage.MouseAdvancedEntry.ValueChanged:connect(function(p)
			p = clampMouseSensitivity(p)
			p = translateGuiMouseSensitivityToEngine(p) -- inferred equivalent call
			setMouseSensitivity(p, newPage.MouseAdvancedEntry)
		end)
	end

	local function createGamepadOptions()
		local function translateEngineGamepadSensitivityToGui(gamepadCameraSensitivity): number -- 1 equivalent call inferred from this helper
			local v = gamepadCameraSensitivity <= 1 and math.floor((gamepadCameraSensitivity - 0.2) / 0.16 + 0.5)
				or math.floor((gamepadCameraSensitivity + 2) / 0.6 + 0.5)
			return if gamepadCameraSensitivity <= 0.2 then 0 else v
		end
		local function translateGuiGamepadSensitivityToEngine(x) -- 1 equivalent call inferred from this helper
			local v = x <= 5 and 0.16 * x + 0.2 or 0.6 * x - 2
			if v <= 0.2 then return 0.2 end
			return v
		end
		local result = translateEngineGamepadSensitivityToGui(gameSettings.GamepadCameraSensitivity) -- inferred equivalent call

		newPage.GamepadSensitivityFrame, newPage.GamepadSensitivityLabel, newPage.GamepadSensitivitySlider = Utility:AddNewRow(
			newPage,
			"Camera Sensitivity",
			"Slider",
			10,
			result
		)
		newPage.GamepadSensitivityFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.GamepadSensitivityFrame
		newPage.GamepadSensitivitySlider.ValueChanged:connect(function(p)
			setCameraSensitivity(translateGuiGamepadSensitivityToEngine(p)) -- inferred equivalent call
		end)
	end

	local function createOverscanOption()
		local function fn()
			local SettingsHub = require(RobloxGui.Modules.Settings.SettingsHub)

			local Overscan = require(RobloxGui.Modules.Shell.Components.Overscan10ft.Overscan)
			Overscan = require(RobloxGui.Modules.Settings.Components.OverscanWrapper)(Overscan)

			local Roact = require(CorePackages.Packages.Roact)
			local tree

			local props = {}
			function props.onUnmount()
				if tree then
					Roact.unmount(tree)

					ContextActionService:UnbindCoreAction("RbxStopOverscanMovement")
					SettingsHub:SetVisibility(true, true)
				end
			end
			props.ImageVisible = false
			props.BackgroundTransparency = 0.2

			SettingsHub:SetVisibility(false, true)

			local function fn2() end
			ContextActionService:BindCoreAction(
				"RbxStopOverscanMovement",
				fn2,
				false,
				Enum.UserInputType.Gamepad1,
				Enum.UserInputType.Gamepad2,
				Enum.UserInputType.Gamepad3,
				Enum.UserInputType.Gamepad4
			)

			local element = Roact.createElement(Overscan, props)
			tree = Roact.mount(element, RobloxGui, tostring(Overscan))
		end

		local styledButton, v, fn2 = Utility:MakeStyledButton(
			"AdjustButton",
			"Adjust",
			UDim2.new(0, 300, 1, -20),
			fn,
			newPage
		)
		v.Font = Theme.font(Enum.Font.SourceSans)
		styledButton.Position = UDim2.new(1, -400, 0, 12)
		styledButton.Size = UDim2.new(0, 300, 0, 40)
		styledButton.Position = UDim2.new(1, -400, 0.5, 0)
		styledButton.AnchorPoint = Vector2.new(0, 0.5)

		if RunService:IsStudio() then
			styledButton.Selectable = false
			styledButton.Active = false
			styledButton.Enabled.Value = false
			v.TextColor3 = Color3.fromRGB(100, 100, 100)
		end

		local newRowObject = Utility:AddNewRowObject(newPage, "Safe Zone", styledButton)
		newRowObject.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.OverscanAdjustButton
		fn2(newRowObject)
	end

	local function createDeveloperConsoleOption()
		local function makeDevConsoleOption()
			local function onOpenDevConsole()
				local DevConsoleMaster = require(script.Parent.Parent.Parent.DevConsoleMaster)
				if DevConsoleMaster then
					DevConsoleMaster:SetVisibility(true)

					local SettingsHub = require(script.Parent.Parent.SettingsHub)
					if SettingsHub then
						SettingsHub:SetVisibility(false)
					end
					reportSettingsChangeForAnalytics("dev_console", "", "pressed")
				end
			end

			if defineFastFlag20 then
				local styledButton, v, fn = Utility:MakeStyledButton(
					"DevConsoleButton",
					"Open",
					UDim2.new(1, 0, 1, -20),
					onOpenDevConsole,
					newPage
				)
				v.Font = Theme.font(Enum.Font.SourceSans)
				styledButton.Size = UDim2.new(0.6, -10, 0, 35)
				styledButton.Position = UDim2.new(0.4, 10, 0.5, 0)
				styledButton.AnchorPoint = Vector2.new(0, 0.5)

				local newRowObject = Utility:AddNewRowObject(newPage, "Developer Console", styledButton, nil, true)
				newRowObject.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.DeveloperConsoleButton
				fn(newRowObject)
			else
				local styledButton, v, fn = Utility:MakeStyledButton(
					"DevConsoleButton",
					"Open",
					UDim2.new(0, 300, 1, -20),
					onOpenDevConsole,
					newPage
				)
				v.Font = Theme.font(Enum.Font.SourceSans)
				styledButton.Size = UDim2.new(0.6, -10, 0, 35)
				styledButton.Position = UDim2.new(1, -400, 0.5, 0)
				styledButton.AnchorPoint = Vector2.new(0, 0.5)

				local newRowObject = Utility:AddNewRowObject(newPage, "Developer Console", styledButton)
				newRowObject.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.DeveloperConsoleButton
				fn(newRowObject)
			end
		end

		if RunService:IsStudio() then
			makeDevConsoleOption()
		else
			spawn(function()
				if PlayerPermissionsModule.CanPlayerManagePlaceAsync(Players.LocalPlayer) then
					makeDevConsoleOption()
				end
			end)
		end
	end

	local function createUiToggleOptions()
		if defineFastFlag19 or defineFastFlag18 then
			local list = {
				{ label = "Custom", type = Enum.GuiType.Custom, layoutOrderKey = "UiToggleRowCustom" },
				{
					label = "CustomBillboards",
					type = Enum.GuiType.CustomBillboards,
					layoutOrderKey = "UiToggleRowBillboards",
				},
				{
					label = "PlayerNameplates",
					type = Enum.GuiType.PlayerNameplates,
					layoutOrderKey = "UiToggleRowNameplates",
				},
			}
			local formatted = RobloxTranslator:FormatByKey("InGame.CommonUI.Label.On")
			local formatted3 = RobloxTranslator:FormatByKey("InGame.CommonUI.Label.Off")

			newPage.uiToggleSelectors = {}

			for k, item in list do
				local label = RobloxTranslator:FormatByKey(
					"Feature.SettingsHub.GameSettings.GuiVisibility.ShowGuiType",
					{ GuiType = item.label }
				)
				local row, frame, selector = Utility:AddNewRow(newPage, label, "Selector", { formatted, formatted3 }, 1)
				row.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER[item.layoutOrderKey]

				selector.IndexChanged:Connect(function(p)
					local v = if GuiService:GetGuiIsVisible(item.type) then 1 else 2

					if v ~= p then
						GuiService:ToggleGuiIsVisibleIfAllowed(item.type)
					end
				end)

				newPage.uiToggleSelectors[item.label] = {
					label = label,
					type = item.type,
					row = row,
					frame = frame,
					selector = selector,
				}
			end

			local formatted4 = RobloxTranslator:FormatByKey("Feature.SettingsHub.GameSettings.GuiVisibility.Freecam")

			newPage.freecamRow, newPage.freecamFrame, newPage.freecamSelector = Utility:AddNewRow(newPage, formatted4, "Selector", {
				formatted3,
				formatted,
			}, 1)
			newPage.freecamRow.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.FreecamToggleRow

			newPage.freecamSelector.IndexChanged:Connect(function(p)
				local freecamEnabled = p == 2
				local freecamScript = LocalPlayer:FindFirstChild("FreecamScript", true)
				if not freecamScript then
					warn("Freecam not present")
					return
				end

				freecamScript:SetAttribute("FreecamEnabled", freecamEnabled)
			end)
		else
			local list = {
				"All visible",
				"Hide nameplates/bubble chat",
			}

			newPage.uiToggleRow, newPage.uiToggleFrame, newPage.uiToggleSelector = Utility:AddNewRow(
				newPage,
				"BillboardGui Visibility",
				"Selector",
				list,
				1
			)
			newPage.uiToggleRow.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.UiToggleRow

			newPage.uiToggleSelector.IndexChanged:connect(function(x)
				GuiService:ToggleGuiIsVisibleIfAllowed(Enum.GuiType.PlayerNameplates)
			end)
		end
	end

	local function updateUiToggleSelection()
		if defineFastFlag19 or defineFastFlag18 then
			if not newPage.uiToggleSelectors then
				return
			end

			for k, uiToggleSelector in newPage.uiToggleSelectors do
				local selectionIndex = if GuiService:GetGuiIsVisible(uiToggleSelector.type) then 1 else 2

				if selectionIndex ~= uiToggleSelector.selector:GetSelectedIndex() then
					uiToggleSelector.selector:SetSelectionIndex(selectionIndex)
				end
			end

			local freecamScript = LocalPlayer:FindFirstChild("FreecamScript", true)
			if freecamScript then
				local freecamEnabled = freecamScript:GetAttribute("FreecamEnabled")
				local selectionIndex = if freecamEnabled then 2 else 1
				newPage.freecamSelector:SetSelectionIndex(selectionIndex)
			end
		else
			if not newPage.uiToggleSelector then
				return
			end

			local selectionIndex = if GuiService:GetGuiIsVisible(Enum.GuiType.PlayerNameplates) then 1 else 2

			if selectionIndex == newPage.uiToggleSelector:GetSelectedIndex() then
				return
			end

			newPage.uiToggleSelector:SetSelectionIndex(selectionIndex)
		end
	end

	local function isValidDeviceList(list, list2, selectionIndex) -- 2 equivalent calls inferred from this helper
		return list
			and list2
			and selectionIndex
			and #list > 0
			and selectionIndex > 0
			and selectionIndex <= #list
			and #list == #list2
	end

	local function SwitchOutputDevice(name, guid) -- 1 equivalent call inferred from this helper
		SoundService:SetOutputDevice(name, guid)
		result:info("[SwitchOutputDevice] Setting SS Speaker Device To {} {}", name, guid)
	end

	local function createDeviceOptions(name)
		local v = newPage[name .. "DeviceIndex"] or 0
		local v3 = newPage[name .. "DeviceNames"] or {}
		local v4 = newPage[name .. "DeviceGuids"] or {}

		local formatted = name == "Input"
			and RobloxTranslator:FormatByKey("Feature.SettingsHub.GameSettings.InputDevice")
			or RobloxTranslator:FormatByKey("Feature.SettingsHub.GameSettings.OutputDevice")
		newPage[name .. "DeviceFrame"], _, newPage[name .. "DeviceSelector"] = Utility:AddNewRow(newPage, formatted, "Selector", v3, v)
		newPage[name .. "DeviceFrame"].LayoutOrder = name == "Input" and SETTINGS_MENU_LAYOUT_ORDER.DeviceFrameInput
			or SETTINGS_MENU_LAYOUT_ORDER.DeviceFrameOutput

		newPage[name .. "DeviceInfo"] = {
			Name = v > 0 and v3[v] or nil,
			Guid = v > 0 and v4[v] or nil,
		}

		newPage[name .. "PrevDeviceName"] = newPage[name .. "DeviceInfo"].Name

		local currentValue = 0
		local fIntVoiceChatDeviceChangeDebounceDelay = GetFIntVoiceChatDeviceChangeDebounceDelay()
		newPage[name .. "DeviceSelector"].IndexChanged:connect(function(key)
			if
				newPage[name .. "DeviceInfo"].Name == newPage[name .. "DeviceNames"][key]
				and newPage[name .. "DeviceInfo"].Guid == newPage[name .. "DeviceGuids"][key]
			then
				return
			end

			local v = currentValue + 1
			currentValue = v
			wait(fIntVoiceChatDeviceChangeDebounceDelay)
			if v == currentValue then
				currentValue = 0
				newPage[name .. "DeviceInfo"] = {
					Name = newPage[name .. "DeviceNames"][key],
					Guid = newPage[name .. "DeviceGuids"][key],
				}

				local name2 = newPage[name .. "DeviceInfo"].Name
				local guid = newPage[name .. "DeviceInfo"].Guid

				if newPage.VoiceChatOptionsEnabled then
					default2:SwitchDevice(name, name2, guid)
				else
					SwitchOutputDevice(name2, guid) -- inferred equivalent call
				end

				if GetFFlagEnableCrossExpVoice() then
					result:debug("[GameSettings] Changing {} device to {} {} ", name, name2, guid)
					if name == "Input" then
						default3:changeInputDevice(name2, guid)
					else
						default3:changeOutputDevice(name2, guid)
					end
				end
				reportSettingsChangeForAnalytics(name, newPage[name .. "PrevDeviceName"], name2)
				newPage[name .. "PrevDeviceName"] = name2
			end
		end)
	end

	local function createBadgeVisibilityOptions() -- 1 equivalent call inferred from this helper
		spawn(function()
			local v = 2
			if PlayerPermissionsModule.IsPlayerInExperienceNameEnabledAsync(LocalPlayer) then
				v = 1
			end
			local formatted = RobloxTranslator:FormatByKey("Feature.SettingsHub.Label.Show")
			local formatted3 = RobloxTranslator:FormatByKey("Feature.SettingsHub.Label.Hide")

			local formatted4
			if defineFastFlag24 then
				formatted4 = RobloxTranslator:FormatByKey("Feature.SettingsHub.GameSettings.MyBadges")
			else
				formatted4 = RobloxTranslator:FormatByKey("Feature.SettingsHub.GameSettings.DisplayBadges")
			end
			local formatted5 = RobloxTranslator:FormatByKey("Feature.SettingsHub.Description.PeoplesNames")

			newPage.badgeVisibleRow, newPage.badgeVisibleFrame, newPage.badgeVisibleSelector = Utility:AddNewRow(newPage, formatted4, "Selector", {
				formatted3,
				formatted,
			}, v, nil, formatted5)
			newPage.badgeVisibleRow.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.BadgeVisibilityFrame

			newPage.badgeVisibleSelector.IndexChanged:connect(function(p)
				gameSettings.BadgeVisible = p == 2
				PlayerPermissionsModule.SetPlayerInExperienceNameEnabled(LocalPlayer, p == 1)
			end)
		end)
	end

	local function createChatModerationOptions()
		local v = {
			title = "CoreScripts.InGameMenu.GameSettings.ReadOnlyView",
			description = "CoreScripts.InGameMenu.GameSettings.ReadOnlyViewDescription",
			on = "InGame.CommonUI.Label.On",
			off = "InGame.CommonUI.Label.Off",
		}

		newPage.ChatModerationFrame, _, newPage.ChatModerationSelector = Utility:AddNewRow(
			newPage,
			localization:Format("CoreScripts.InGameMenu.GameSettings.ReadOnlyView"),
			"Selector",
			{ localization:Format("InGame.CommonUI.Label.Off"), localization:Format("InGame.CommonUI.Label.On") },
			1,
			nil,
			localization:Format("CoreScripts.InGameMenu.GameSettings.ReadOnlyViewDescription")
		)
		newPage.ChatModerationFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.ChatModerationFrame
		newPage.ChatModerationFrame.Visible = false

		local getChatModerationStore = require(CorePackages.Workspace.Packages.ExpChat).Stores.GetChatModerationStore
		local chatModerationStore = getChatModerationStore(false)

		newPage.ChatModerationDisposeEffect = Signals.createEffect(function(p)
			newPage.ChatModerationFrame.Visible = chatModerationStore.getIsSettingVisible(p)

			local isSettingEnabled = chatModerationStore.getIsSettingEnabled(p)
			local selectionIndex = if isSettingEnabled then 2 else 1
			if newPage.ChatModerationSelector:GetSelectedIndex() ~= selectionIndex then
				newPage.ChatModerationSelector:SetSelectionIndex(selectionIndex)
			end
		end)
		newPage.ChatModerationSelector.IndexChanged:connect(function(p)
			local isSettingEnabled = p == 2
			chatModerationStore.setIsSettingEnabled(isSettingEnabled)
			reportSettingsChangeForAnalytics("moderate_chat", not isSettingEnabled, isSettingEnabled)
		end)

		chatModerationStore.initialize()
	end

	local function createAIRephraseSettingOptions()
		local formatted = RobloxTranslator:FormatByKey("CoreScripts.InGameMenu.GameSettings.AIRephraseMessages")
		local formatted3 = RobloxTranslator:FormatByKey("CoreScripts.InGameMenu.GameSettings.AIRephraseMessagesDescription")
		local formatted4 = RobloxTranslator:FormatByKey("InGame.CommonUI.Label.On")
		local formatted5 = RobloxTranslator:FormatByKey("InGame.CommonUI.Label.Off")

		newPage.AIRephraseFrame, _, newPage.AIRephraseSelector = Utility:AddNewRow(
			newPage,
			formatted,
			"Selector",
			{ formatted5, formatted4 },
			1,
			nil,
			formatted3
		)
		newPage.AIRephraseFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.AIRephraseFrame
		newPage.AIRephraseFrame.Visible = false

		local getUserChatSettingsStore = require(CorePackages.Workspace.Packages.ExpChat).Stores.GetUserChatSettingsStore
		local result = getUserChatSettingsStore.getAIRephraseSettingStore(false)
		local fIntDebounceAIRephraseSettingDelay = GetFIntDebounceAIRephraseSettingDelay()
		local flag = fIntDebounceAIRephraseSettingDelay > 0
		local selectionIndex = if result.getIsSettingEnabled(false) then 2 else 1

		newPage.AIRephraseDisposeEffect = Signals.createEffect(function(p)
			newPage.AIRephraseFrame.Visible = result.getIsSettingVisible(p)

			local isSettingEnabled = result.getIsSettingEnabled(p)
			local selectionIndex2 = if isSettingEnabled then 2 else 1
			if newPage.AIRephraseSelector:GetSelectedIndex() ~= selectionIndex2 then
				selectionIndex = selectionIndex2
				newPage.AIRephraseSelector:SetSelectionIndex(selectionIndex2)
			end
		end)

		local function onIndexChanged(p) -- 1 equivalent call inferred from this helper
			if p == selectionIndex then
				return
			end
			local isSettingEnabled = p == 2

			task.spawn(function()
				local result2 = TextChatService:OnUserChatSettingUpdateAsync(
					"allowAIRephrase",
					isSettingEnabled and "Enabled" or "Disabled"
				)
				if result2 then
					result.setIsSettingEnabled(isSettingEnabled)
					selectionIndex = p
					reportSettingsChangeForAnalytics("ai_rephrase", not isSettingEnabled, isSettingEnabled)
				else
					newPage.AIRephraseSelector:SetSelectionIndex(selectionIndex)
				end
			end)
		end
		if defineFastFlag25 then
			if flag then
				local thread
				newPage.AIRephraseSelector.IndexChanged:connect(function(p)
					if thread then
						task.cancel(thread)
					end
					thread = task.delay(fIntDebounceAIRephraseSettingDelay, function()
						thread = nil
						onIndexChanged(p) -- inferred equivalent call
					end)
				end)
			else
				newPage.AIRephraseSelector.IndexChanged:connect(onIndexChanged)
			end
		else
			newPage.AIRephraseSelector.IndexChanged:connect(if flag then ThrottleFunctionCall(
				fIntDebounceAIRephraseSettingDelay,
				onIndexChanged
			) else onIndexChanged)
		end
	end

	local function createChatSummariesSettingOptions()
		local formatted = RobloxTranslator:FormatByKey("CoreScripts.InGameMenu.GameSettings.ChatSummaries")
		local formatted3 = RobloxTranslator:FormatByKey("CoreScripts.InGameMenu.GameSettings.ChatSummariesDescription")
		local formatted4 = RobloxTranslator:FormatByKey("InGame.CommonUI.Label.On")
		local formatted5 = RobloxTranslator:FormatByKey("InGame.CommonUI.Label.Off")

		newPage.ChatSummariesFrame, _, newPage.ChatSummariesSelector = Utility:AddNewRow(
			newPage,
			formatted,
			"Selector",
			{ formatted5, formatted4 },
			1,
			nil,
			formatted3
		)
		newPage.ChatSummariesFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.ChatSummariesFrame
		newPage.ChatSummariesFrame.Visible = false

		local getUserChatSettingsStore = require(CorePackages.Workspace.Packages.ExpChat).Stores.GetUserChatSettingsStore
		local chatSummariesSettingStore = getUserChatSettingsStore.getChatSummariesSettingStore(false)
		local fIntDebounceChatSummariesSettingDelay = GetFIntDebounceChatSummariesSettingDelay()
		local flag = fIntDebounceChatSummariesSettingDelay > 0
		local selectionIndex = if chatSummariesSettingStore.getIsSettingEnabled(false) then 2 else 1

		newPage.ChatSummariesDisposeEffect = Signals.createEffect(function(p)
			newPage.ChatSummariesFrame.Visible = chatSummariesSettingStore.getIsSettingVisible(p)

			local isSettingEnabled = chatSummariesSettingStore.getIsSettingEnabled(p)
			local selectionIndex2 = if isSettingEnabled then 2 else 1
			if newPage.ChatSummariesSelector:GetSelectedIndex() ~= selectionIndex2 then
				selectionIndex = selectionIndex2
				newPage.ChatSummariesSelector:SetSelectionIndex(selectionIndex2)
			end
		end)

		local function onIndexChanged(p) -- 1 equivalent call inferred from this helper
			if p == selectionIndex then
				return
			end
			local isSettingEnabled = p == 2

			task.spawn(function()
				local result = TextChatService:OnUserChatSettingUpdateAsync(
					"AllowThirdPartySummary",
					isSettingEnabled and "Enabled" or "Disabled"
				)
				if result then
					chatSummariesSettingStore.setIsSettingEnabled(isSettingEnabled)
					selectionIndex = p
					reportSettingsChangeForAnalytics("chat_summaries", not isSettingEnabled, isSettingEnabled)
				else
					newPage.ChatSummariesSelector:SetSelectionIndex(selectionIndex)
				end
			end)
		end
		if flag then
			local thread
			newPage.ChatSummariesSelector.IndexChanged:connect(function(p)
				if thread then
					task.cancel(thread)
				end
				thread = task.delay(fIntDebounceChatSummariesSettingDelay, function()
					thread = nil
					onIndexChanged(p) -- inferred equivalent call
				end)
			end)
		else
			newPage.ChatSummariesSelector.IndexChanged:connect(onIndexChanged)
		end
	end

	local function createVoiceTypingModeSettingOptions()
		local modes = { "standard", "continuous" }

		local function formatWithFallback(p: string, p2: string) -- 3 equivalent calls inferred from this helper
			local success, result2 = pcall(function()
				return localization:Format(p)
			end)
			if not success then
				result:debug("[GameSettings] createVoiceTypingModeSettingOptions missing translation for {}", p)
				return p2
			end
			return result2
		end

		newPage.VoiceTypingModeFrame, _, newPage.VoiceTypingModeSelector = Utility:AddNewRow(
			newPage,
			formatWithFallback("CoreScripts.InGameMenu.GameSettings.VoiceTypingMode", "Voice typing mode"), -- inferred equivalent call
			"Selector",
			{
				formatWithFallback("CoreScripts.InGameMenu.GameSettings.VoiceTypingModeStandard", "Manual Send"), -- inferred equivalent call
				formatWithFallback("CoreScripts.InGameMenu.GameSettings.VoiceTypingModeContinuous", "Auto Send"), -- inferred equivalent call
			},
			1
		)
		newPage.VoiceTypingModeFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.VoiceTypingModeFrame

		local getDictationModeSettingStore = require(CorePackages.Workspace.Packages.ExpChat).Stores.GetDictationModeSettingStore
		local dictationModeSettingStore = getDictationModeSettingStore(false)

		newPage.VoiceTypingModeDisposeEffect = Signals.createEffect(function(p)
			local index = table.find(modes, dictationModeSettingStore.getMode(p)) or 1
			if newPage.VoiceTypingModeSelector:GetSelectedIndex() ~= index then
				newPage.VoiceTypingModeSelector:SetSelectionIndex(index)
			end
		end)

		newPage.VoiceTypingModeSelector.IndexChanged:connect(function(key)
			local mode = dictationModeSettingStore.getMode(false)
			local mode2 = modes[key]
			if mode2 == nil or mode2 == mode then
				return
			end
			dictationModeSettingStore.setMode(mode2)
			reportSettingsChangeForAnalytics("voice_typing_mode", mode, mode2)
		end)
	end

	local function createChatNotificationsSettingOptions()
		local ToastNotification = require(CorePackages.Workspace.Packages.ToastNotification)
		local default = ToastNotification.ToastNotificationSnoozeManager.default
		local notificationGroups = ToastNotification.NotificationGroups
		local toastNotificationTypeModule = ToastNotification.ToastNotificationTypeModule
		local notificationSnoozedSignal = ToastNotification.Signals.NotificationSnoozedSignal
		local notificationTypeEnum = toastNotificationTypeModule.NotificationTypeEnum
		local snoozeActionEnum = toastNotificationTypeModule.SnoozeActionEnum

		local config = {
			Off = 1,
			On = 2,
		}

		local formatted = RobloxTranslator:FormatByKey("Feature.Chat.Label.InGameFriendsChatNotifications")
		local formatted3 = RobloxTranslator:FormatByKey("InGame.CommonUI.Label.On")
		local formatted4 = RobloxTranslator:FormatByKey("InGame.CommonUI.Label.Off")

		local function getSelectorIndex(): number
			return if default:isSnoozedNotificationType(notificationTypeEnum.ChatNewMessage) then 1 else 2
		end

		local v
		if default:isSnoozedNotificationType(notificationTypeEnum.ChatNewMessage) then
			v = config.Off
		else
			v = config.On
		end

		newPage.ChatNotificationsFrame, _, newPage.ChatNotificationsSelector = Utility:AddNewRow(
			newPage,
			formatted,
			"Selector",
			{ formatted4, formatted3 },
			v
		)
		newPage.ChatNotificationsFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.ChatNotificationsFrame

		newPage.ChatNotificationsSelector.IndexChanged:connect(function(p)
			if p == v then
				return
			end

			local old_value = v == 2
			local new_value = p == 2
			v = p

			if new_value then
				default:unmuteNotification({
					notificationType = notificationGroups.ChatLandingNotificationsGroup,
					context = "InGameSettings",
				})
			else
				default:snoozeNotification({
					notificationType = notificationGroups.ChatLandingNotificationsGroup,
					durationMinutes = -1,
					context = "InGameSettings",
				})
			end

			reportSettingsChangeForAnalytics("chat_notifications", old_value, new_value)
		end)

		notificationSnoozedSignal:connect(function(p)
			if p.notificationType ~= notificationTypeEnum.ChatNewMessage then
				return
			end

			local selectionIndex = if p.actionType == snoozeActionEnum.Mute then 1 else 2

			if newPage.ChatNotificationsSelector:GetSelectedIndex() ~= selectionIndex then
				v = selectionIndex
				newPage.ChatNotificationsSelector:SetSelectionIndex(selectionIndex)
			end
		end)

		newPage.Displayed.Event:Connect(function()
			local selectionIndex
			if default:isSnoozedNotificationType(notificationTypeEnum.ChatNewMessage) then
				selectionIndex = config.Off
			else
				selectionIndex = config.On
			end

			if newPage.ChatNotificationsSelector:GetSelectedIndex() ~= selectionIndex then
				v = selectionIndex
				newPage.ChatNotificationsSelector:SetSelectionIndex(selectionIndex)
			end
		end)
	end

	local function createCameraDeviceOptions()
		local cameraDeviceIndex = newPage.CameraDeviceIndex or 1
		local cameraDeviceNames = newPage.CameraDeviceNames or {}
		local cameraDeviceGuids = newPage.CameraDeviceGuids or {}

		newPage.CameraDeviceFrame, _, newPage.CameraDeviceSelector = Utility:AddNewRow(
			newPage,
			formatted2,
			"Selector",
			cameraDeviceNames,
			cameraDeviceIndex
		)
		newPage.CameraDeviceFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.CameraDeviceFrame

		newPage.CameraDeviceInfo = {
			Name = cameraDeviceIndex > 0 and cameraDeviceNames[cameraDeviceIndex] or nil,
			Guid = cameraDeviceIndex > 0 and cameraDeviceGuids[cameraDeviceIndex] or nil,
		}

		newPage.prevCameraDeviceName = newPage.CameraDeviceInfo.Name

		newPage.CameraDeviceSelector.IndexChanged:connect(function(key)
			if
				newPage.CameraDeviceInfo.Name == newPage.CameraDeviceNames[key]
				and newPage.CameraDeviceInfo.Guid == newPage.CameraDeviceGuids[key]
			then
				return
			end

			newPage.CameraDeviceInfo = {
				Name = newPage.CameraDeviceNames[key],
				Guid = newPage.CameraDeviceGuids[key],
			}

			local guid = newPage.CameraDeviceInfo.Guid
			result:info("Changed webcam to: {}", guid)
			UserGameSettings.DefaultCameraID = guid
			reportSettingsChangeForAnalytics(
				"video_camera",
				newPage.prevCameraDeviceName or "None",
				newPage.CameraDeviceInfo.Name
			)
			newPage.prevCameraDeviceName = newPage.CameraDeviceInfo.Name
		end)
	end

	local function updateAudioDevices(name)
		local success, result2, list, selectionIndex = pcall(function()
			if name == "Input" then
				return SoundService:GetInputDevices()
			end
			return SoundService:GetOutputDevices()
		end)

		if success and isValidDeviceList(result2, list, selectionIndex) then -- inferred equivalent call
			if list[1] == "" then
				result2[1] = localization:Format("CoreScripts.InGameMenu.GameSettings.Default") .. " (" .. result2[1]
					.. ")"
			end

			newPage[name .. "DeviceNames"] = result2
			newPage[name .. "DeviceGuids"] = list
			newPage[name .. "DeviceIndex"] = selectionIndex
		else
			if GetFFlagVoiceChatUILogging() then
				result:warning("Errors in get {} device info", name)
			end
			newPage[name .. "DeviceNames"] = {}
			newPage[name .. "DeviceGuids"] = {}
			newPage[name .. "DeviceIndex"] = 0
		end

		if newPage[name .. "DeviceSelector"] then
			newPage[name .. "DeviceSelector"]:UpdateOptions(result2)
			newPage[name .. "DeviceSelector"]:SetSelectionIndex(selectionIndex)
		else
			createDeviceOptions(name)
		end
	end

	local function updateVoiceChatDevices(name)
		if name ~= "Input" and name ~= "Output" and GetFFlagVoiceChatUILogging() then
			result:warning("{} is not supported in VoiceChat devices", name)
		end

		local success, result2, list, selectionIndex = pcall(function()
			if name == "Input" then
				return SoundService:GetInputDevices()
			end
			return SoundService:GetOutputDevices()
		end)

		if success and isValidDeviceList(result2, list, selectionIndex) then -- inferred equivalent call
			if list[1] == "" then
				result2[1] = localization:Format("CoreScripts.InGameMenu.GameSettings.Default") .. " (" .. result2[1]
					.. ")"
			end

			newPage[name .. "DeviceNames"] = result2
			newPage[name .. "DeviceGuids"] = list
			newPage[name .. "DeviceIndex"] = selectionIndex
		else
			if GetFFlagVoiceChatUILogging() then
				if #result2 > 0 then
					result:warning(
						"Errors in get {} device info success: {}",
						name,
						success
					)
				else
					result:warning("Empty deviceNames list for {}", name)
				end
			end
			newPage[name .. "DeviceNames"] = {}
			newPage[name .. "DeviceGuids"] = {}
			newPage[name .. "DeviceIndex"] = 0
		end

		if newPage[name .. "DeviceSelector"] then
			newPage[name .. "DeviceSelector"]:UpdateOptions(result2)
			newPage[name .. "DeviceSelector"]:SetSelectionIndex(selectionIndex)
		else
			createDeviceOptions(name)
		end

		if newPage[name .. "DeviceFrame"] then
			if #result2 > 0 then
				newPage[name .. "DeviceFrame"].Visible = true
			else
				newPage[name .. "DeviceFrame"].Visible = false
			end
		end
	end

	local function updateCameraDevices()
		local cameraDevices = VideoCaptureService:GetCameraDevices()
		local cameraDeviceNames = {}
		local cameraDeviceGuids = {}
		local selectionIndex = 1
		table.insert(cameraDeviceNames, cameraDeviceName)
		table.insert(cameraDeviceGuids, "{DefaultDeviceGuid}")
		for cameraDeviceGuid, cameraDevice in pairs(cameraDevices) do
			if cameraDeviceGuid == UserGameSettings.DefaultCameraID then
				selectionIndex = #cameraDeviceNames + 1
			end
			table.insert(cameraDeviceNames, cameraDevice)
			table.insert(cameraDeviceGuids, cameraDeviceGuid)
		end

		newPage.CameraDeviceNames = cameraDeviceNames
		newPage.CameraDeviceGuids = cameraDeviceGuids
		newPage.CameraDeviceIndex = 0

		if newPage.CameraDeviceSelector then
			newPage.CameraDeviceSelector:UpdateOptions(cameraDeviceNames)
		else
			createCameraDeviceOptions()
		end

		newPage.CameraDeviceSelector:SetSelectionIndex(selectionIndex)
	end

	local deviceListChangedConnection
	local devicesChangedConnection

	local function updateAudioOptions()
		if newPage.VoiceChatOptionsEnabled then
			updateVoiceChatDevices("Input")
			updateVoiceChatDevices("Output")
		else
			if GetFFlagEnableCrossExpVoice() and default3:getIsConnected() then
				updateAudioDevices("Input")
			end
			updateAudioDevices("Output")
		end
	end

	local function setupDeviceChangedListener() -- 1 equivalent call inferred from this helper
		if SoundService.DeviceListChanged then
			deviceListChangedConnection = SoundService.DeviceListChanged:Connect(function()
				if newPage.PageOpen then
					updateAudioOptions()
				end
			end)
		end
	end

	local function setupVideoCameraDeviceChangedListener() -- 2 equivalent calls inferred from this helper
		if VideoCaptureService.DevicesChanged then
			devicesChangedConnection = VideoCaptureService.DevicesChanged:Connect(function()
				if newPage.PageOpen then
					updateCameraDevices()
				end
			end)
		end
	end

	local function teardownDeviceChangedListener() -- 1 equivalent call inferred from this helper
		if SoundService.DeviceListChanged and deviceListChangedConnection then
			deviceListChangedConnection:Disconnect()
		end
	end

	local function teardownVideoCameraDeviceChangedListener() -- 1 equivalent call inferred from this helper
		if VideoCaptureService.DevicesChanged and devicesChangedConnection then
			devicesChangedConnection:Disconnect()
			devicesChangedConnection = nil
		end
	end

	local heartbeatConnection
	local viewportSizeChangedConnection
	local currentCameraChangedConnection

	local function setupUIScaleViewportChangedListener()
		if not ruUserScalePreferenceAPI then
			return
		end

		if FFlagUIScaleEngineOptions and not heartbeatConnection then
			local elapsed = 0
			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				elapsed += dt
				if elapsed >= 0.1 and newPage.PageOpen then
					elapsed = 0
					refreshUIScaleRows()
				end
			end)
		end

		local function rebindToCurrentCamera()
			if viewportSizeChangedConnection then
				viewportSizeChangedConnection:Disconnect()
				viewportSizeChangedConnection = nil
			end
			local currentCamera = workspace.CurrentCamera
			if not currentCamera then
				return
			end
			viewportSizeChangedConnection = currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				if newPage.PageOpen then
					if FFlagUIScaleEngineOptions then
						refreshUIScaleRows()
					else
						createUIScaleOptions() -- inferred equivalent call
					end
				end
			end)
		end

		rebindToCurrentCamera()

		currentCameraChangedConnection = workspace:GetPropertyChangedSignal("CurrentCamera")
			:Connect(rebindToCurrentCamera)
	end

	local function teardownUIScaleViewportChangedListener() -- 1 equivalent call inferred from this helper
		if heartbeatConnection then
			heartbeatConnection:Disconnect()
			heartbeatConnection = nil
		end
		if viewportSizeChangedConnection then
			viewportSizeChangedConnection:Disconnect()
			viewportSizeChangedConnection = nil
		end
		if currentCameraChangedConnection then
			currentCameraChangedConnection:Disconnect()
			currentCameraChangedConnection = nil
		end

		lastMin = nil
		lastValue = nil
	end

	local function checkVoiceChatOptions() -- 1 equivalent call inferred from this helper
		if default2:VoiceChatAvailable() then
			newPage.VoiceChatOptionsEnabled = true
		end
	end

	local function updateInputDeviceVisibility()
		local voiceChatOptionsEnabled = newPage.VoiceChatOptionsEnabled
			or GetFFlagEnableCrossExpVoice() and default3:getIsConnected()
		if newPage.InputDeviceFrame then
			newPage.InputDeviceFrame.Visible = voiceChatOptionsEnabled
		end
	end

	local flag3 = false
	local flag4
	if defineFastFlag8 then
		flag4 = false
	end

	local function syncSelectorToVoiceState(voiceChatState) -- 5 equivalent calls inferred from this helper
		local voiceConnectDisconnectSelector = newPage.VoiceConnectDisconnectSelector
		if not voiceConnectDisconnectSelector then
			return
		end
		local voiceToggleDisplayState = default2:GetVoiceToggleDisplayState(voiceChatState)
		local selectionIndex = if voiceToggleDisplayState then dict2[voiceToggleDisplayState] else nil

		if selectionIndex and voiceConnectDisconnectSelector:GetSelectedIndex() ~= selectionIndex then
			voiceConnectDisconnectSelector:SetSelectionIndex(selectionIndex)
		end
	end
	local function createVoiceChatSelector()
		if defineFastFlag6 and newPage.VoiceConnectDisconnectFrame and newPage.VoiceConnectDisconnectSelector then
			return
		end

		local formatted = localization:Format("Feature.GameDetails.Label.VoiceChat")
		local localizationFormatted = localization:Format("Feature.SettingsHub.Label.Disconnected")
		local formatted3 = localization:Format("Feature.SettingsHub.Label.Connected")

		local v3 = if default2:VoiceChatEnded() then 1 else 2

		newPage.VoiceConnectDisconnectFrame, _, newPage.VoiceConnectDisconnectSelector = Utility:AddNewRow(newPage, formatted, "Selector", {
			localizationFormatted,
			formatted3,
		}, v3)
		newPage.VoiceConnectDisconnectFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.VoiceConnectDisconnectSelector

		local service = default2:getService()
		if v then
			syncSelectorToVoiceState(nil) -- inferred equivalent call

			newPage.Displayed.Event:Connect(function()
				syncSelectorToVoiceState(nil) -- inferred equivalent call
			end)
		elseif service and not defineFastFlag8 then
			service.StateChanged:Connect(function(oldState, newState)
				if defineFastFlag6 then
					if oldState == newState then
						return
					elseif
						newState == Enum.VoiceChatState.Joined
						and newPage.VoiceConnectDisconnectSelector:GetSelectedIndex() ~= 2
					then
						newPage.VoiceConnectDisconnectSelector:SetSelectionIndex(2)
					elseif
						(
							newState == Enum.VoiceChatState.Ended
							or newState == Enum.VoiceChatState.Failed
							or newState == Enum.VoiceChatState.Idle
						)
						and newPage.VoiceConnectDisconnectSelector:GetSelectedIndex() ~= 1
					then
						newPage.VoiceConnectDisconnectSelector:SetSelectionIndex(1)
					end
				else
					if oldState == newState then
						return
					elseif newState == Enum.VoiceChatState.Joined then
						newPage.VoiceConnectDisconnectSelector:SetSelectionIndex(2)
					elseif default2:VoiceChatEnded() then
						newPage.VoiceConnectDisconnectSelector:SetSelectionIndex(1)
					end
				end
			end)
		end

		local v4 = v3

		local fIntDebounceDisconnectButtonDelay = GetFIntDebounceDisconnectButtonDelay()
		local flag = fIntDebounceDisconnectButtonDelay > 0

		local function fn(p)
			if p == v4 then
				return
			end

			v4 = p

			if defineFastFlag8 and flag4 then
				return
			end

			if FFlagVoiceRewarmTelemetry then
				local connectDisconnectButtonAnalyticsData, v, v5, v6 = default2:GetConnectDisconnectButtonAnalyticsData(p == 2)
				default2.Analytics:reportJoinVoiceButtonEventWithVoiceSessionId(
					"clicked",
					connectDisconnectButtonAnalyticsData,
					v,
					v5,
					v6,
					default2.joinVoiceButtonContext
				)
			else
				default2.Analytics:reportJoinVoiceButtonEventWithVoiceSessionId(
					"clicked",
					default2:GetConnectDisconnectButtonAnalyticsData(p == 2)
				)
			end

			if p == 2 then
				default2.pendingConnectionSource = VoiceChatConstants.VOICE_CONNECTION_SOURCE.SETTINGS_TOGGLE_ON
				default2:JoinVoice()
			elseif defineFastFlag11 then
				local service = default2:getService()
				local isFailed = service ~= nil and service.VoiceChatState == Enum.VoiceChatState.Failed
				if not default2:VoiceChatEnded() and not isFailed then
					default2.pendingDisconnectReason = VoiceChatConstants.VOICE_DISCONNECT_REASON.USER_DISCONNECT
					default2:Leave()
				end
			elseif not default2:VoiceChatEnded() then
				default2.pendingDisconnectReason = VoiceChatConstants.VOICE_DISCONNECT_REASON.USER_DISCONNECT
				default2:Leave()
			end

			if flag3 then
				task.spawn(function()
					task.wait(0.5)
					if p ~= 1 then
						newPage.VoiceConnectDisconnectSelector:SetSelectionIndex(1)
					end
				end)
			end
		end

		if v then
			local function fn2(p)
				default2:UserToggleVoice(p == 2)

				if flag3 and p ~= 1 then
					task.delay(0.5, function()
						newPage.VoiceConnectDisconnectSelector:SetSelectionIndex(1)
					end)
				end
			end
			local fn3 = if flag then ThrottleFunctionCall(fIntDebounceDisconnectButtonDelay, fn2) else fn2
			if defineFastFlag12 and flag then
				fn3 = debounce(fn2, fIntDebounceDisconnectButtonDelay)
			end

			newPage.VoiceConnectDisconnectSelector.IndexChanged:connect(function(p, flag)
				if flag then
					fn3(p)
				end
			end)
		else
			newPage.VoiceConnectDisconnectSelector.IndexChanged:connect(
				if flag then ThrottleFunctionCall(fIntDebounceDisconnectButtonDelay, fn) else fn
			)
		end

		if defineFastFlag4 then
			newPage.VoiceConnectDisconnectFrame.SelectionChanged:Connect(function(flag, selectedCoreObject, p)
				if
					p
					and selectedCoreObject
					and selectedCoreObject.Parent
					and selectedCoreObject.Parent.Name == formatted .. "Frame"
					and p.Name == "ImageButton"
					and newPage.Active
				then
					GuiService.SelectedCoreObject = selectedCoreObject
				end
			end)
		end

		default2:subscribe("OnStateChanged", function(flag, voiceChatState)
			if v then
				syncSelectorToVoiceState(voiceChatState) -- inferred equivalent call
			else
				if defineFastFlag8 then
					flag4 = true
					if defineFastFlag10 then
						if
							voiceChatState == Enum.VoiceChatState.Joined
							and newPage.VoiceConnectDisconnectSelector:GetSelectedIndex() ~= 2
						then
							newPage.VoiceConnectDisconnectSelector:SetSelectionIndex(2)
						end
					elseif voiceChatState == Enum.VoiceChatState.Joined then
						newPage.VoiceConnectDisconnectSelector:SetSelectionIndex(2)
					end
				end

				if defineFastFlag10 then
					if
						voiceChatState == Enum.VoiceChatState.Failed
						and newPage.VoiceConnectDisconnectSelector:GetSelectedIndex() ~= 1
					then
						newPage.VoiceConnectDisconnectSelector:SetSelectionIndex(1)
					end
				elseif voiceChatState == Enum.VoiceChatState.Failed then
					newPage.VoiceConnectDisconnectSelector:SetSelectionIndex(1)
				end

				if defineFastFlag8 then
					if defineFastFlag9 then
						task.defer(function()
							flag4 = false
						end)
					else
						flag4 = false
					end
				end
			end
		end)

		default2:subscribe("OnRequestMicPermissionRejected", function()
			task.spawn(function()
				task.wait(0.5)
				flag3 = true
				if v then
					syncSelectorToVoiceState(nil) -- inferred equivalent call
				else
					if defineFastFlag8 then
						flag4 = true
					end
					newPage.VoiceConnectDisconnectSelector:SetSelectionIndex(1)
					if defineFastFlag8 then
						if defineFastFlag9 then
							task.defer(function()
								flag4 = false
							end)
						else
							flag4 = false
						end
					end
				end
			end)
		end)
	end

	local function createVRComfortSettingOptions()
		local enumItems = Enum.VRComfortSetting:GetEnumItems()
		local dict = {
			title = "CoreScripts.InGameMenu.PageTitle.VRComfortSettings",
			description = "CoreScripts.InGameMenu.GameSettings.ComfortSettingsDescription",
			["Enum.VRComfortSetting.Comfort"] = "CoreScripts.InGameMenu.GameSettings.ComfortSettingComfort",
			["Enum.VRComfortSetting.Normal"] = "CoreScripts.InGameMenu.GameSettings.ComfortSettingNormal",
			["Enum.VRComfortSetting.Expert"] = "CoreScripts.InGameMenu.GameSettings.ComfortSettingExpert",
			["Enum.VRComfortSetting.Custom"] = "CoreScripts.InGameMenu.GameSettings.ComfortSettingCustom",
			vignetteEnabled = "CoreScripts.InGameMenu.GameSettings.VignetteEnabled",
			steppedRotationEnabled = "CoreScripts.InGameMenu.GameSettings.VRSteppedRotationEnabled",
			thirdPersonFixedCamEnabled = "CoreScripts.InGameMenu.GameSettings.VRThirdPersonFixedCamEnabled",
			on = "InGame.CommonUI.Label.On",
			off = "InGame.CommonUI.Label.Off",
		}

		local values = {}
		for i, enumItem in ipairs(enumItems) do
			values[i] = localization:Format(dict[tostring(enumItem)])
		end

		local index = table.find(enumItems, gameSettings.VRComfortSetting)
		newPage.VRComfortSettingFrame, newPage.VRComfortSettingLabel, newPage.VRComfortSettingSelector = Utility:AddNewRow(
			newPage,
			localization:Format("CoreScripts.InGameMenu.PageTitle.VRComfortSettings"),
			"Selector",
			values,
			index,
			nil,
			localization:Format("CoreScripts.InGameMenu.GameSettings.ComfortSettingsDescription")
		)
		newPage.VRComfortSettingFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.VRComfortSettingFrame

		local v = if gameSettings.VignetteEnabled then 1 else 2
		newPage.VRVignetteEnabledFrame, newPage.VRVignetteEnabledLabel, newPage.VRVignetteEnabledSelector = Utility:AddNewRow(
			newPage,
			localization:Format("CoreScripts.InGameMenu.GameSettings.VignetteEnabled"),
			"Selector",
			{ localization:Format("InGame.CommonUI.Label.On"), localization:Format("InGame.CommonUI.Label.Off") },
			v
		)
		newPage.VRVignetteEnabledFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.VRVignetteEnabledFrame

		local v3 = if gameSettings.VRSmoothRotationEnabled then 2 else 1

		newPage.VRSteppedRotationEnabledFrame, newPage.VRSteppedRotationEnabledLabel, newPage.VRSteppedRotationEnabledSelector = Utility:AddNewRow(
			newPage,
			localization:Format("CoreScripts.InGameMenu.GameSettings.VRSteppedRotationEnabled"),
			"Selector",
			{ localization:Format("InGame.CommonUI.Label.On"), localization:Format("InGame.CommonUI.Label.Off") },
			v3
		)
		newPage.VRSteppedRotationEnabledFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.VRSteppedRotationEnabledFrame

		local v4 = if gameSettings.VRThirdPersonFollowCamEnabled then 2 else 1

		newPage.VRThirdPersonFixedCamEnabledFrame, newPage.VRThirdPersonFixedCamEnabledLabel, newPage.VRThirdPersonFixedCamEnabledSelector = Utility:AddNewRow(
			newPage,
			localization:Format("CoreScripts.InGameMenu.GameSettings.VRThirdPersonFixedCamEnabled"),
			"Selector",
			{ localization:Format("InGame.CommonUI.Label.On"), localization:Format("InGame.CommonUI.Label.Off") },
			v4
		)
		newPage.VRThirdPersonFixedCamEnabledFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.VRThirdPersonFixedCamEnabledFrame

		local function fn(vrComfortSetting)
			if vrComfortSetting == Enum.VRComfortSetting.Custom then
				newPage.VRVignetteEnabledSelector:SetZIndex(2)
				newPage.VRVignetteEnabledLabel.ZIndex = 2
				newPage.VRVignetteEnabledSelector:SetInteractable(true)
				newPage.VRSteppedRotationEnabledSelector:SetZIndex(2)
				newPage.VRSteppedRotationEnabledLabel.ZIndex = 2
				newPage.VRSteppedRotationEnabledSelector:SetInteractable(true)
				newPage.VRThirdPersonFixedCamEnabledSelector:SetZIndex(2)
				newPage.VRThirdPersonFixedCamEnabledLabel.ZIndex = 2
				newPage.VRThirdPersonFixedCamEnabledSelector:SetInteractable(true)
			else
				newPage.VRVignetteEnabledSelector:SetZIndex(1)
				newPage.VRVignetteEnabledLabel.ZIndex = 1
				newPage.VRVignetteEnabledSelector:SetInteractable(false)
				newPage.VRSteppedRotationEnabledSelector:SetZIndex(1)
				newPage.VRSteppedRotationEnabledLabel.ZIndex = 1
				newPage.VRSteppedRotationEnabledSelector:SetInteractable(false)
				newPage.VRThirdPersonFixedCamEnabledSelector:SetZIndex(1)
				newPage.VRThirdPersonFixedCamEnabledLabel.ZIndex = 1
				newPage.VRThirdPersonFixedCamEnabledSelector:SetInteractable(false)
			end
		end

		newPage.VRComfortSettingSelector.IndexChanged:connect(function(key)
			local vrComfortSetting = enumItems[key]
			gameSettings.VRComfortSetting = vrComfortSetting
			fn(vrComfortSetting)
		end)
		fn(gameSettings.VRComfortSetting)

		newPage.VRVignetteEnabledSelector.IndexChanged:connect(function(p)
			if gameSettings.VRComfortSetting == Enum.VRComfortSetting.Custom then
				gameSettings.VignetteEnabledCustomOption = p == 1
			end
		end)

		newPage.VRSteppedRotationEnabledSelector.IndexChanged:connect(function(p)
			if gameSettings.VRComfortSetting == Enum.VRComfortSetting.Custom then
				gameSettings.VRSmoothRotationEnabledCustomOption = p == 2
			end
		end)

		newPage.VRThirdPersonFixedCamEnabledSelector.IndexChanged:connect(function(p)
			if gameSettings.VRComfortSetting == Enum.VRComfortSetting.Custom then
				gameSettings.VRThirdPersonFollowCamEnabledCustomOption = p == 2
			end
		end)

		gameSettings:GetPropertyChangedSignal("VRComfortSetting"):Connect(function()
			local index = table.find(enumItems, gameSettings.VRComfortSetting)
			if newPage.VRComfortSettingSelector:GetSelectedIndex() ~= index then
				newPage.VRComfortSettingSelector:SetSelectionIndex(index)
			end
		end)

		gameSettings:GetPropertyChangedSignal("VignetteEnabled"):Connect(function()
			local selectionIndex = if gameSettings.VignetteEnabled then 1 else 2
			if newPage.VRVignetteEnabledSelector:GetSelectedIndex() ~= selectionIndex then
				newPage.VRVignetteEnabledSelector:SetSelectionIndex(selectionIndex)
			end
		end)

		gameSettings:GetPropertyChangedSignal("VRSmoothRotationEnabled"):Connect(function()
			local selectionIndex = if gameSettings.VRSmoothRotationEnabled then 2 else 1
			if newPage.VRSteppedRotationEnabledSelector:GetSelectedIndex() ~= selectionIndex then
				newPage.VRSteppedRotationEnabledSelector:SetSelectionIndex(selectionIndex)
			end
		end)

		gameSettings:GetPropertyChangedSignal("VRThirdPersonFollowCamEnabled"):Connect(function()
			local selectionIndex = if gameSettings.VRThirdPersonFollowCamEnabled then 2 else 1
			if newPage.VRThirdPersonFixedCamEnabledSelector:GetSelectedIndex() ~= selectionIndex then
				newPage.VRThirdPersonFixedCamEnabledSelector:SetSelectionIndex(selectionIndex)
			end
		end)
	end

	local function createVRSafetyBubbleModeOptions()
		local enumItems = Enum.VRSafetyBubbleMode:GetEnumItems()
		local dict = {
			title = "CoreScripts.InGameMenu.GameSettings.SafetyBubbleModeTitle",
			description = "CoreScripts.InGameMenu.GameSettings.SafetyBubbleModeDescription",
			["Enum.VRSafetyBubbleMode.NoOne"] = "CoreScripts.InGameMenu.GameSettings.SafetyBubbleModeNoOne",
			["Enum.VRSafetyBubbleMode.OnlyFriends"] = "CoreScripts.InGameMenu.GameSettings.SafetyBubbleModeOnlyFriends",
			["Enum.VRSafetyBubbleMode.Anyone"] = "CoreScripts.InGameMenu.GameSettings.SafetyBubbleModeAnyone",
		}

		local values = {}
		for i, enumItem in ipairs(enumItems) do
			values[i] = localization:Format(dict[tostring(enumItem)])
		end

		local index = table.find(enumItems, gameSettings.VRSafetyBubbleMode)
		task.defer(function()
			newPage.VRSafetyBubbleModeFrame, newPage.VRSafetyBubbleModeLabel, newPage.VRSafetyBubbleModeSelector = Utility:AddNewRow(
				newPage,
				localization:Format("CoreScripts.InGameMenu.GameSettings.SafetyBubbleModeTitle"),
				"DropDown",
				values,
				index,
				nil,
				localization:Format("CoreScripts.InGameMenu.GameSettings.SafetyBubbleModeDescription")
			)
			newPage.VRSafetyBubbleModeFrame.LayoutOrder = SETTINGS_MENU_LAYOUT_ORDER.VRSafetyBubbleModeFrame

			newPage.VRSafetyBubbleModeSelector.IndexChanged:connect(function(key)
				gameSettings.VRSafetyBubbleMode = enumItems[key]
			end)

			gameSettings:GetPropertyChangedSignal("VRSafetyBubbleMode"):Connect(function()
				local index = table.find(enumItems, gameSettings.VRSafetyBubbleMode)
				if newPage.VRSafetyBubbleModeSelector:GetSelectedIndex() ~= index then
					newPage.VRSafetyBubbleModeSelector:SetSelectionIndex(index)
				end
			end)
		end)
	end

	newPage.VoiceChatOptionsEnabled = false

	local fn
	if game:GetEngineFeature("VoiceChatSupported") then
		spawn(function()
			if
				(not defineFastFlag2 and default2:EligibleForFaeUpsell() or default2:IsSeamlessVoice())
				and default2:verifyUniverseAndPlaceCanUseVoice()
			then
				createVoiceChatSelector()

				if isVoiceFocused() and newPage.VoiceConnectDisconnectFrame then
					newPage.VoiceConnectDisconnectFrame.Visible = false
				end
				observeIsVoiceFocused(function(flag)
					if flag then
						if newPage.VoiceConnectDisconnectFrame then
							newPage.VoiceConnectDisconnectFrame.Visible = false
						end
					elseif newPage.VoiceConnectDisconnectFrame then
						newPage.VoiceConnectDisconnectFrame.Visible = true
					end
				end)
			end
			default2:asyncInit()
				:andThen(function()
					VoiceChatService = default2:getService()
					checkVoiceChatOptions() -- inferred equivalent call
					if FFlagVoiceVolumeControlsEnableVoiceChatVolumeSlider and newPage.VoiceChatVolumeFrame then
						local function updateVoiceChatVolumeVisibility(p) -- 4 equivalent calls inferred from this helper
							local success, result2 = pcall(function()
								local VoiceChatService = game:GetService("VoiceChatService")
								local service = default2:getService()

								local voiceChatState
								if defineFastFlag13 then
									voiceChatState = p or service and service.VoiceChatState
								else
									voiceChatState = service and service.VoiceChatState
								end
								local isJoined = voiceChatState == Enum.VoiceChatState.Joined
								local useNewAudioApi = VoiceChatService and VoiceChatService.UseNewAudioApi

								local voiceFocused = defineFastFlag15
									and GetFFlagEnableCrossExpVoice()
									and GetFFlagFixSeamlessVoiceIntegrationWithPrivateVoice()
									and isVoiceFocused()
								newPage.VoiceChatVolumeFrame.Visible = VoiceVolumeControlsEligibility.isVoiceChatVolumeSliderVisible(
									isJoined,
									useNewAudioApi
								)
									and not voiceFocused
							end)
							if not success then
								result:debug("[GameSettings] updateVoiceChatVolumeVisibility ERROR:", result2)
							end
						end

						updateVoiceChatVolumeVisibility(nil) -- inferred equivalent call

						if
							defineFastFlag15
							and GetFFlagEnableCrossExpVoice()
							and GetFFlagFixSeamlessVoiceIntegrationWithPrivateVoice()
						then
							observeIsVoiceFocused(function()
								updateVoiceChatVolumeVisibility(nil) -- inferred equivalent call
							end)
						end
						if defineFastFlag13 then
							default2:subscribe("OnStateChanged", function(flag, p)
								updateVoiceChatVolumeVisibility(p) -- inferred equivalent call
							end)
						else
							local service = default2:getService()
							if service then
								service.StateChanged:Connect(function()
									updateVoiceChatVolumeVisibility(nil) -- inferred equivalent call
								end)
							end
						end
					end

					if
						defineFastFlag6
						and default2:UserVoiceEnabled()
						and default2:verifyUniverseAndPlaceCanUseVoice()
					then
						createVoiceChatSelector()
					end

					if not GetFFlagEnableUniveralVoiceToasts() then
						default2:CheckAndShowNotAudiblePrompt()

						local voiceFocused = defineFastFlag15
							and GetFFlagEnableCrossExpVoice()
							and GetFFlagFixSeamlessVoiceIntegrationWithPrivateVoice()
							and isVoiceFocused()

						if FFlagVoiceVolumeControlsEnableNotAudibleVoiceChatVolumeToast and not voiceFocused then
							default2:ShowNotAudiblePromptVoiceChatVolume()
						end
					end

					if v then
						syncSelectorToVoiceState(nil) -- inferred equivalent call
					elseif defineFastFlag8 and defineFastFlag9 then
						flag4 = true

						newPage.VoiceConnectDisconnectSelector:SetSelectionIndex(2)

						task.defer(function()
							flag4 = false
						end)
					else
						newPage.VoiceConnectDisconnectSelector:SetSelectionIndex(2)
					end
				end)
				:catch(function()
					if GetFFlagVoiceChatUILogging() then
						result:warning("Failed to init VoiceChatServiceManager")
					end

					if not GetFFlagEnableUniveralVoiceToasts() then
						default2:CheckAndShowPermissionPrompt()
					end
				end)
		end)
	end
	if GetFFlagEnableCrossExpVoice() and (not isInExperienceUIVREnabled or not isSpatial()) then
		local eventConnection = default3.ExperienceJoined.Event:Connect(function()
			local voiceChatOptionsEnabled = newPage.VoiceChatOptionsEnabled
				or GetFFlagEnableCrossExpVoice() and default3:getIsConnected()
			if newPage[config2.Input .. "DeviceFrame"] then
				newPage[config2.Input .. "DeviceFrame"].Visible = voiceChatOptionsEnabled
			end
		end)
		local eventConnection2 = default3.ExperienceLeft.Event:Connect(function()
			local voiceChatOptionsEnabled = newPage.VoiceChatOptionsEnabled
				or GetFFlagEnableCrossExpVoice() and default3:getIsConnected()
			if newPage[config2.Input .. "DeviceFrame"] then
				newPage[config2.Input .. "DeviceFrame"].Visible = voiceChatOptionsEnabled
			end
		end)
		fn = function()
			if eventConnection then
				eventConnection:Disconnect()
				eventConnection = nil
			end
			if eventConnection2 then
				eventConnection2:Disconnect()
				eventConnection2 = nil
			end
		end
	end

	newPage.VideoOptionsEnabled = false
	local connection
	local function fn2() -- 1 equivalent call inferred from this helper
		if connection then
			connection:disconnect()
			connection = nil
		end
	end
	if GetFFlagSelfViewCameraSettings() and (not isInExperienceUIVREnabled or not isSpatial()) then
		local function fn3(p)
			newPage.VideoOptionsEnabled = p.hasCameraPermissions
		end

		if isCamEnabledForUserAndPlace() then
			getCamMicPermissions(
				fn3,
				{ default.Permissions.CAMERA_ACCESS },
				true
			)

			if connection then
				connection:disconnect()
			end
			connection = cameraDevicePermissionGrantedSignal:connect(function()
				newPage.VideoOptionsEnabled = true
				updateCameraDevices()
				setupVideoCameraDeviceChangedListener() -- inferred equivalent call
			end)
		end
	end

	if not isInExperienceUIVREnabled then
		createCameraModeOptions(
			not isEnabled
				and (
					UserInputService.TouchEnabled
					or UserInputService.MouseEnabled
					or UserInputService.KeyboardEnabled
				)
		)
	end

	local function fn3() -- 1 equivalent call inferred from this helper
		if gameSettings.IsUsingGamepadCameraSensitivity then
			createGamepadOptions()
		else
			local isUsingGamepadCameraSensitivityChangedConnection
			isUsingGamepadCameraSensitivityChangedConnection = gameSettings:GetPropertyChangedSignal("IsUsingGamepadCameraSensitivity")
				:connect(function()
					if gameSettings.IsUsingGamepadCameraSensitivity then
						if isUsingGamepadCameraSensitivityChangedConnection then
							isUsingGamepadCameraSensitivityChangedConnection:disconnect()
						end
						createGamepadOptions()
					end
				end)
		end
	end

	if UserInputService.MouseEnabled then
		createMouseOptions()
	elseif UserInputService.GamepadEnabled then
		if gameSettings.IsUsingGamepadCameraSensitivity then
			createGamepadOptions()
		else
			local isUsingGamepadCameraSensitivityChangedConnection
			isUsingGamepadCameraSensitivityChangedConnection = gameSettings:GetPropertyChangedSignal("IsUsingGamepadCameraSensitivity")
				:connect(function()
					if gameSettings.IsUsingGamepadCameraSensitivity then
						if isUsingGamepadCameraSensitivityChangedConnection then
							isUsingGamepadCameraSensitivityChangedConnection:disconnect()
						end
						createGamepadOptions()
					end
				end)
		end
	else
		local gamepadConnectedConnection
		gamepadConnectedConnection = UserInputService.GamepadConnected:connect(function()
			if gamepadConnectedConnection then
				gamepadConnectedConnection:disconnect()
			end
			fn3() -- inferred equivalent call
		end)
	end

	if not isInExperienceUIVREnabled then
		if gameSettings.IsUsingCameraYInverted then
			createCameraInvertedOptions()
		else
			local changedConnection
			changedConnection = gameSettings.Changed:connect(function(kind)
				if kind == "IsUsingCameraYInverted" and gameSettings.IsUsingCameraYInverted then
					changedConnection:disconnect()
					createCameraInvertedOptions()
				end
			end)
		end
	end

	if isInExperienceUIVREnabled then
		if isSpatial() then
			createVRComfortSettingOptions()
			createVRSafetyBubbleModeOptions()
		else
			createCameraModeOptions(
				not isEnabled
					and (
						UserInputService.TouchEnabled
						or UserInputService.MouseEnabled
						or UserInputService.KeyboardEnabled
					)
			)

			if gameSettings.IsUsingCameraYInverted then
				createCameraInvertedOptions()
			else
				local changedConnection
				changedConnection = gameSettings.Changed:connect(function(kind)
					if kind == "IsUsingCameraYInverted" and gameSettings.IsUsingCameraYInverted then
						changedConnection:disconnect()
						createCameraInvertedOptions()
					end
				end)
			end

			createReducedMotionOptions()
			createPreferredTransparencyOptions()
		end
	end

	createVolumeOptions()
	if FFlagVoiceVolumeControlsEnableVoiceChatVolumeSlider then
		createVoiceChatVolumeOptions()
	end

	if
		fFlagVoiceVolumeControlsEnableVoiceVolumeImpressionsTelemetry
		and FFlagVoiceVolumeControlsEnableVoiceChatVolumeSlider
	then
		local flag5 = false

		newPage.Displayed.Event:Connect(function()
			flag5 = true
			if newPage.VoiceChatVolumeFrame and newPage.VoiceChatVolumeFrame.Visible then
				default2:RecordGameSettingsOpened()
			end
		end)

		newPage.Hidden.Event:Connect(function()
			flag5 = false
		end)

		newPage.VoiceChatVolumeFrame:GetPropertyChangedSignal("Visible"):Connect(function()
			if newPage.VoiceChatVolumeFrame.Visible and flag5 then
				default2:RecordGameSettingsOpened()
			end
		end)
	end
	if hasPartyVoiceVolume then
		createPartyVoiceVolumeOptions()
	end
	if FFlagFriendsCallingCallVolumeSlider then
		createCallVolumeOptions()
	end

	createHapticsToggle()
	createGraphicsOptions()
	if defineFastFlag and GetFFlagEnablePlayerNamesEnabledSetting() then
		createPlayerNamesEnabledOptions()
	end

	if game:GetEngineFeature("InExperiencePlayerChoiceToggle") then
		PlayerChoiceTranslationSettingInitializer(newPage, SETTINGS_MENU_LAYOUT_ORDER, reportSettingsChangeForAnalytics)
	end

	if not isInExperienceUIVREnabled then
		createReducedMotionOptions()
		createPreferredTransparencyOptions()
	end
	createPreferredTextSizeOptions()
	if FFlagUIScaleEngineOptions then
		createUIScaleRows()
	elseif ruUserScalePreferenceAPI then
		createUIScaleOptions() -- inferred equivalent call
	end

	createUiNavigationKeyBindOptions()

	if not CachedPolicyService:IsSubjectToChinaPolicies() then
		createPerformanceStatsOptions()
	end

	if v2 then
		createMicroProfilerOptions()
	end

	if isEnabled and getAppFeaturePolicies().getSupportsOverscan() then
		createOverscanOption()
	end

	if defineFastFlag and FFlagBadgeVisibilitySettingEnabled then
		createBadgeVisibilityOptions() -- inferred equivalent call
	end
	if FFlagEnableModerateChatRemoteEvent then
		createChatModerationOptions()
	end

	if FFlagAIRephraseSettingEnabled then
		createAIRephraseSettingOptions()
	end

	if FFlagChatSummariesSettingEnabled then
		createChatSummariesSettingOptions()
	end

	if fFlagExpChatDictation then
		createVoiceTypingModeSettingOptions()
	end
	createChatNotificationsSettingOptions()

	createDeveloperConsoleOption()

	if AccountSectionInitializer then
		newPage.AccountDivider = renderSettingsDivider({
			layoutOrder = SETTINGS_MENU_LAYOUT_ORDER.AccountDivider,
			parent = newPage.Page,
		})
		newPage.AccountHeader = renderSettingsHeader({
			headerText = "CoreScripts.InGameMenu.GameSettings.AccountHeader",
			layoutOrder = SETTINGS_MENU_LAYOUT_ORDER.AccountHeader,
			parent = newPage.Page,
		})
		AccountSectionInitializer(newPage, SETTINGS_MENU_LAYOUT_ORDER, reportSettingsChangeForAnalytics)
	end

	GetHasGuiHidingPermission(RunService:IsStudio(), LocalPlayer, PlayerPermissionsModule)
		:andThen(function(flag)
			if flag then
				createUiToggleOptions()
			end
		end)
		:catch(function(message)
			warn(message)
		end)

	flag = true
	if VRService.VREnabled then
		onVRSettingsReady() -- inferred equivalent call
	end

	if renderMoreSettingsBanner then
		newPage.MoreSettingsBanner = renderMoreSettingsBanner({
			layoutOrder = SETTINGS_MENU_LAYOUT_ORDER.MoreSettingsBanner,
			parent = newPage.Page,
		})
	end

	newPage.AudioHeader = renderSettingsHeader({
		headerText = "CoreScripts.InGameMenu.GameSettings.AudioHeader",
		layoutOrder = SETTINGS_MENU_LAYOUT_ORDER.AudioHeader,
		parent = newPage.Page,
	})
	newPage.AudioDivider = renderSettingsDivider({
		layoutOrder = SETTINGS_MENU_LAYOUT_ORDER.AudioDivider,
		parent = newPage.Page,
	})
	newPage.DisplayHeader = renderSettingsHeader({
		headerText = "CoreScripts.InGameMenu.GameSettings.DisplayHeader",
		layoutOrder = SETTINGS_MENU_LAYOUT_ORDER.DisplayHeader,
		parent = newPage.Page,
	})
	newPage.DisplayDivider = renderSettingsDivider({
		layoutOrder = SETTINGS_MENU_LAYOUT_ORDER.DisplayDivider,
		parent = newPage.Page,
	})
	if not isSpatial() then
		newPage.LanguageHeader = renderSettingsHeader({
			headerText = "CoreScripts.InGameMenu.GameSettings.LanguageHeader",
			layoutOrder = SETTINGS_MENU_LAYOUT_ORDER.LanguageHeader,
			parent = newPage.Page,
		})
		newPage.LanguageDivider = renderSettingsDivider({
			layoutOrder = SETTINGS_MENU_LAYOUT_ORDER.LanguageDivider,
			parent = newPage.Page,
		})
	end
	newPage.ViewAndControlsHeader = renderSettingsHeader({
		headerText = "CoreScripts.InGameMenu.GameSettings.ViewandControlsHeader",
		layoutOrder = SETTINGS_MENU_LAYOUT_ORDER.ViewAndControlsHeader,
		parent = newPage.Page,
	})

	newPage.TabHeader.Name = "GameSettingsTab"
	local iconscommonsettings = Migration.uiblox["icons/common/settings"]
	newPage.TabHeader.TabLabel.Icon.Text = iconscommonsettings.name
	newPage.TabHeader.TabLabel.Icon.FontFace = BuilderIcons.Font[iconscommonsettings.variant]
	newPage.TabHeader.TabLabel.Title.Text = "Settings"

	newPage.Page.ZIndex = 5

	if newPage.PageListLayout then
		newPage.PageListLayout.Padding = UDim.new(0, 0)
	end

	newPage.PageOpen = false

	if game:GetEngineFeature("ExperienceStateCaptureMinMemEnabled") then
		newPage.FeedbackEntryPointEnabled = true
	end

	local function staticFeedbackEntryPointChecksPassed(): boolean -- 1 equivalent call inferred from this helper
		if RunService:IsStudio() then
			return false
		end

		if game:GetEngineFeature("CaptureModeEnabled") == false then
			return false
		end

		if defineFastFlag21 and isEnabled then
			return false
		end

		return true
	end

	function newPage.OpenSettingsPage()
		newPage.PageOpen = true

		if isInExperienceUIVREnabled and isSpatial() then
			return
		end

		if FFlagUIScaleEngineOptions then
			refreshUIScaleRows()
		elseif ruUserScalePreferenceAPI then
			createUIScaleOptions() -- inferred equivalent call
		end

		if
			GetFFlagLazyInitiateExperienceLanguageSwitcher()
			and not newPage.LanguageSwitcherInitialized
			and isLangaugeSelectionDropdownEnabled()
			and GetFFlagEnableLocalesForExperienceLanguageSwitcher()
		then
			newPage.LanguageSwitcherInitialized = true
			ExperienceLanguageSwitcherInitializer(newPage, SETTINGS_MENU_LAYOUT_ORDER, reportSettingsChangeForAnalytics)
		end

		updateAudioOptions()
		setupDeviceChangedListener() -- inferred equivalent call
		if ruUserScalePreferenceAPI then
			setupUIScaleViewportChangedListener()
		end
		newPage.startVolume = gameSettings.MasterVolume
		if
			FFlagVoiceVolumeControlsEnableNotAudibleVoiceChatVolumeToast
			and FFlagVoiceVolumeControlsEnableVoiceChatVolumeSlider
		then
			newPage.maxVoiceChatVolumeDuringSession = gameSettings.VoiceChatVolume
		end

		if
			GetFFlagSelfViewCameraSettings()
			and newPage.VideoOptionsEnabled
			and game:GetEngineFeature("VideoCaptureService")
		then
			updateCameraDevices()
			setupVideoCameraDeviceChangedListener() -- inferred equivalent call
		end

		updateUiToggleSelection()

		if
			game:GetEngineFeature("ExperienceStateCaptureMinMemEnabled")
			and newPage.toggleFeedbackModeButton
			and newPage.toggleFeedbackModeText
		then
			newPage.FeedbackEntryPointEnabled = ExperienceStateCaptureService ~= nil
				and ExperienceStateCaptureService:CanEnterCaptureMode()
			if newPage.FeedbackEntryPointEnabled then
				newPage.toggleFeedbackModeButton.Active = true
				newPage.toggleFeedbackModeButton.Enabled.Value = true
				newPage.toggleFeedbackModeText.Text = robloxTranslatorText
			else
				newPage.toggleFeedbackModeButton.Active = false
				newPage.toggleFeedbackModeButton.Enabled.Value = false
				newPage.toggleFeedbackModeText.TextColor3 = Theme.color(
					"ButtonNonInteractable",
					Color3.fromRGB(100, 100, 100)
				)
				newPage.toggleFeedbackModeText.Text = text
			end
		end
		table.insert(newPage.LastSelectableObjects, getLastValueChangerFrame(newPage))
		if FFlagIEMTabFocusNav then
			table.insert(newPage.FirstSelectableObjects, getFirstValueChangerFrame(newPage))
			newPage.FirstSelectableObjectsUpdated:fire()
		end
	end

	function newPage.CloseSettingsPage()
		newPage.PageOpen = false

		if isInExperienceUIVREnabled and isSpatial() then
			return
		end
		teardownDeviceChangedListener() -- inferred equivalent call

		if ruUserScalePreferenceAPI then
			teardownUIScaleViewportChangedListener() -- inferred equivalent call
		end
		if GetFFlagEnableCrossExpVoice() and fn then
			fn()
		end
		if GetFFlagSelfViewCameraSettings() then
			if game:GetEngineFeature("VideoCaptureService") then
				teardownVideoCameraDeviceChangedListener() -- inferred equivalent call
			end
			fn2() -- inferred equivalent call
		end

		if
			game:GetEngineFeature("VoiceChatSupported")
			and newPage.VoiceChatOptionsEnabled
			and newPage.startVolume ~= nil
			and newPage.startVolume > 0
		then
			default2:CheckAndShowNotAudiblePrompt()
		end

		if
			game:GetEngineFeature("VoiceChatSupported")
			and newPage.VoiceChatOptionsEnabled
			and FFlagVoiceVolumeControlsEnableNotAudibleVoiceChatVolumeToast
			and FFlagVoiceVolumeControlsEnableVoiceChatVolumeSlider
			and newPage.maxVoiceChatVolumeDuringSession ~= nil
			and newPage.maxVoiceChatVolumeDuringSession > 0
		then
			default2:ShowNotAudiblePromptVoiceChatVolume()
		end
	end

	function isLangaugeSelectionDropdownEnabled(): boolean
		if game:GetEngineFeature("EnableSetExperienceSettingsLocaleIdApi") ~= true then
			return false
		end

		if LocalPlayer.UserId % 1000 + 1 <= game:GetFastInt("V1MenuLanguageSelectionFeaturePerMillageRollout") then
			return true
		end

		local v1MenuLanguageSelectionFeatureForcedUserIds = game:GetFastString("V1MenuLanguageSelectionFeatureForcedUserIds")
		for match in v1MenuLanguageSelectionFeatureForcedUserIds:gmatch("%d+") do
			if tonumber(match) == LocalPlayer.UserId then
				return true
			end
		end

		return false
	end

	function newPage.SetHub(flag, hubRef)
		newPage.HubRef = hubRef

		if isInExperienceUIVREnabled and isSpatial() then
			return
		end

		if isLangaugeSelectionDropdownEnabled() then
			if GetFFlagEnableLocalesForExperienceLanguageSwitcher() then
				if not GetFFlagLazyInitiateExperienceLanguageSwitcher() then
					ExperienceLanguageSwitcherInitializer(
						newPage,
						SETTINGS_MENU_LAYOUT_ORDER,
						reportSettingsChangeForAnalytics
					)
				end
			else
				createTranslationOptions()
			end
		end

		if game:GetEngineFeature("EnableTCSChatTranslation") and GetFFlagChatTranslationSettingEnabled() then
			if GetFFlagChatTranslationHoldoutEnabled() then
				local fStringChatTranslationLayerName = GetFStringChatTranslationLayerName()
				local chatTranslationLayerData = getChatTranslationLayerData(fStringChatTranslationLayerName)

				if not chatTranslationLayerData.ChatTranslationEnabled then
					if textChatServiceSettingsSaved then
						if GetFFlagChatTranslationNewDefaults() then
							if gameSettings.ChatTranslationLocale == "" then
								gameSettings.ChatTranslationEnabled = false
								gameSettings.ChatTranslationLocale = "en_us"
							end
						else
							gameSettings.ChatTranslationEnabled = false
						end
					else
						pcall(function()
							TextChatService.ChatTranslationEnabled = false
						end)
					end
				elseif GetFFlagChatTranslationForceSetting() then
					gameSettings.ChatTranslationEnabled = true
				end
			end

			ChatTranslationOptionsWithChatLanguageSwitcherInitializer(
				newPage,
				SETTINGS_MENU_LAYOUT_ORDER,
				reportSettingsChangeForAnalytics
			)
		end
		if staticFeedbackEntryPointChecksPassed() then -- inferred equivalent call
			createFeedbackModeOptions()
		end
	end
	return newPage
end

local newPage = Initialize()

return newPage