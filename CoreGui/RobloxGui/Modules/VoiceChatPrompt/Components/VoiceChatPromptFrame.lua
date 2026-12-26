local CorePackages = game:GetService("CorePackages")
local ContextActionService = game:GetService("ContextActionService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local Roact = require(CorePackages.Packages.Roact)
local t = require(CorePackages.Packages.t)

local FFlagVoiceChatBanDurationUseServerTime = require(script.Parent.Parent.Parent.VoiceChat.Flags.FFlagVoiceChatBanDurationUseServerTime)
local Cryo = require(CorePackages.Packages.Cryo)

local renderWithCoreScriptsStyleProvider = require(script.Parent.Parent.Parent.Common.renderWithCoreScriptsStyleProvider)
local ExternalEventConnection = require(CorePackages.Workspace.Packages.RoactUtils).ExternalEventConnection

local Responsive = require(CorePackages.Workspace.Packages.Responsive)
local useLastInput = Responsive.useLastInput

local UIBlox = require(CorePackages.Packages.UIBlox)
local GetTextSize = require(CorePackages.Workspace.Packages.Style).GetTextSize
local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local Toast = UIBlox.App.Dialog.Toast
local Images = UIBlox.App.ImageSet.Images
local useStyle = UIBlox.Core.Style.useStyle
local validateStyle = UIBlox.Style.Validator.validateStyle

local PromptType = require(script.Parent.Parent.PromptType)
local InGameMenuPolicy = require(script.Parent.Parent.Parent.InGameMenu.InGameMenuPolicy)
local VoiceChatConsentModal = require(script.Parent.VoiceChatConsentModal)
local VoiceChatTooltip = require(script.Parent.VoiceChatTooltip)
local DevicePermissionsModal = require(script.Parent.DevicePermissionsModal)

local Assets = require(script.Parent.Parent.Parent.InGameMenu.Resources.Assets)

local VoiceChatCore = require(CorePackages.Workspace.Packages.VoiceChatCore)
local getFFlagMicConsumerRegistry = VoiceChatCore.Flags and VoiceChatCore.Flags.GetFFlagMicConsumerRegistry
local VoiceChat = require(CorePackages.Workspace.Packages.VoiceChat)

local Flags = VoiceChat.Flags

local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local GetFFlagEnableVoicePromptReasonText = require(RobloxGui.Modules.Flags.GetFFlagEnableVoicePromptReasonText)
local GetFFlagSupportGamepadNavInVoiceModals = Flags.GetFFlagSupportGamepadNavInVoiceModals

local GetFIntVoiceToxicityToastDurationSeconds = require(RobloxGui.Modules.Flags.GetFIntVoiceToxicityToastDurationSeconds)
local defineFastFlag = game:DefineFastFlag("VoiceChatOnlyReportVoiceBans", false)
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagAgeCheckJoinIntentUnmutes = SharedFlags.FFlagAgeCheckJoinIntentUnmutes
local GetFFlagShowDevicePermissionsModal = SharedFlags.GetFFlagShowDevicePermissionsModal

local rbxAnalyticsServiceExposePlaySessionId = game:GetEngineFeature("RbxAnalyticsServiceExposePlaySessionId")
local GetFIntVoiceJoinM3ToastDurationSeconds = require(RobloxGui.Modules.Flags.GetFIntVoiceJoinM3ToastDurationSeconds)

local GetFFlagEnableSeamlessVoiceDataConsentToast = require(RobloxGui.Modules.Flags.GetFFlagEnableSeamlessVoiceDataConsentToast)

local GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2 = require(script.Parent.Parent.Parent.VoiceChat.Flags.GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2)
local VoiceNudgeUseNewDACopy = require(script.Parent.Parent.Parent.VoiceChat.Helpers.VoiceNudgeUseNewDACopy)
local defineFastFlag2 = game:DefineFastFlag("VoiceNudgeUseNewConfirmButton", false)

local FFlagVoiceVolumeControlsEnableNotAudibleVoiceChatVolumeToast = require(script.Parent.Parent.Parent.VoiceChat.Flags.FFlagVoiceVolumeControlsEnableNotAudibleVoiceChatVolumeToast)
local FFlagMicPrivacyToastInformative = require(RobloxGui.Modules.VoiceChat.Flags.FFlagMicPrivacyToastInformative)

local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local LocalizationService = game:GetService("LocalizationService")
local Localization = require(CorePackages.Workspace.Packages.InExperienceLocales).Localization
local localization = Localization.new(LocalizationService.RobloxLocaleId)

local white = Color3.fromRGB(255, 255, 255)
local color = Color3.fromRGB(220, 220, 220)

local function formatMicPromptText(player, p) -- 4 equivalent calls inferred from this helper
	if not getFFlagMicConsumerRegistry() then
		return nil
	end

	local success, result = pcall(function()
		return localization:Format(player)
	end)
	return if success then result else p
end

local function getMicPermissionDeniedTitle()
	return formatMicPromptText("Feature.SettingsHub.Prompt.MicPermissionDenied", "Can't access microphone") -- inferred equivalent call
end

local function getMicFirstUnmutePrivacyTitle()
	return formatMicPromptText("Feature.SettingsHub.Prompt.MicFirstUnmutePrivacy", "Microphone is active") -- inferred equivalent call
end

local function getMicPermissionDeniedSubtitle()
	return formatMicPromptText( -- inferred equivalent call
		"Feature.SettingsHub.Prompt.Subtitle.MicPermissionDenied",
		"To use your microphone, tap here to update your device settings."
	)
end

local function getMicFirstUnmutePrivacySubtitle()
	return formatMicPromptText( -- inferred equivalent call
		FFlagMicPrivacyToastInformative and "Feature.SettingsHub.Prompt.Subtitle.MicActivePrivacyInfo"
			or "Feature.SettingsHub.Prompt.Subtitle.MicFirstUnmutePrivacy",
		FFlagMicPrivacyToastInformative and "We process and then delete your audio per our privacy policy."
			or "We process and then delete your audio. Tap to view our privacy policy."
	)
end

local _VoiceChatPromptFrame = Roact.PureComponent:extend("VoiceChatPromptFrame")

local titleTexts = {
	[PromptType.None] = "",
	[PromptType.NotAudible] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.NotAudible"),
	[PromptType.NotAudibleVoiceChatVolume] = if FFlagVoiceVolumeControlsEnableNotAudibleVoiceChatVolumeToast
		then localization:Format("Feature.SettingsHub.Prompt.NotAudible")
		else nil,

	[PromptType.Permission] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.MicrophonePermission"),
	[PromptType.Retry] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.MicrophonePermission"),
	[PromptType.Place] = "Exceeds Max Players",
	[PromptType.User] = "Not Eligible for Voice",
	[PromptType.VoiceChatSuspendedTemporaryAvatarChat] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.MicAndCameraUseSuspended"),

	[PromptType.VoiceChatSuspendedTemporary] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.MicUseSuspended"),

	[PromptType.VoiceChatSuspendedTemporaryB] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.VoiceChatSuspended"),

	[PromptType.VoiceChatSuspendedPermanent] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.VoiceChatSuspended"),

	[PromptType.VoiceLoading] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Connecting"),
	[PromptType.VoiceToxicityModal] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.RememberRules"),
	[PromptType.VoiceToxicityToast] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.RememberRules"),
	[PromptType.VoiceToxicityFeedbackToast] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.ThankYouForFeedback"),

	[PromptType.VoiceChatSuspendedTemporaryToast] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.MicUseSuspended"),

	[PromptType.VoiceConsentDeclinedToast] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.ChangeYourMind"),
	[PromptType.VoiceConsentAcceptedToast] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.JoinedVoiceChat"),
	[PromptType.VoiceConsentModalV1] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.GetVoiceChat"),
	[PromptType.VoiceConsentModalV2] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.VoiceChatWithOthers"),
	[PromptType.VoiceConsentModalV3] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.GetVoiceChat"),
	[PromptType.JoinedVoiceToast] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.JoinedVoiceChat"),
	[PromptType.JoinVoiceSTUX] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.JoinedVoiceChat"),
	[PromptType.LeaveVoice] = localization:Format("Feature.SettingsHub.Prompt.LeaveVoiceChatV2"),
	[PromptType.JoinVoice] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.JoinedVoiceChatV2"),
	[PromptType.DevicePermissionsModal] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.NeedMicrophoneAccess"),

	[PromptType.VoiceDataConsentOptOutToast] = if GetFFlagEnableSeamlessVoiceDataConsentToast()
		then localization:Format("Feature.SettingsHub.Prompt.Title.ImproveVoiceChat")
		else nil,

	[PromptType.UnifiedJoinVoiceToast] = localization:Format("Feature.SettingsHub.Prompt.JoinedVoiceChatV3"),
	[PromptType.AgeCheckForVoiceToast] = localization:Format("Feature.SettingsHub.Prompt.Title.AgeCheckForVoiceToast"),
	[PromptType.UpdateOnAutoJoinToast] = localization:Format("Feature.SettingsHub.Prompt.UpdateToVoiceChat"),
	[PromptType.VoiceChatSuspendedTemporaryBV2] = if GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2()
		then RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.VoiceChatSuspendedV2")
		else nil,

	[PromptType.VoiceToxicityModalV2] = if GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2()
		then RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.RememberRulesVoiceChat")
		else nil,

	[PromptType.VoiceToxicityToastV2] = if GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2()
		then RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.RememberRulesVoiceChat")
		else nil,

	[PromptType.MicPermissionDenied] = getMicPermissionDeniedTitle,
	[PromptType.MicFirstUnmutePrivacy] = getMicFirstUnmutePrivacyTitle,
}

local values = {
	[PromptType.None] = "",
	[PromptType.NotAudible] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.NotAudible"),
	[PromptType.NotAudibleVoiceChatVolume] = if FFlagVoiceVolumeControlsEnableNotAudibleVoiceChatVolumeToast
		then localization:Format("Feature.SettingsHub.Prompt.Subtitle.NotAudibleVoiceChatVolume")
		else nil,

	[PromptType.Permission] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.MicrophonePermission"),
	[PromptType.Retry] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.Retry"),
	[PromptType.Place] = "Spatial voice is only available for places with Max Players of 30 or less.",
	[PromptType.User] = "This account is not eligible to use Spatial Voice.",
	[PromptType.VoiceChatSuspendedTemporary] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.Microphone"),

	[PromptType.VoiceChatSuspendedTemporaryAvatarChat] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.MicAndCamera"),

	[PromptType.VoiceChatSuspendedTemporaryB] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.TemporaryVoiceBan1"),

	[PromptType.VoiceChatSuspendedPermanent] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.Revoked"),

	[PromptType.VoiceLoading] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.Connecting"),
	[PromptType.VoiceToxicityModal] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.VoiceToxicityModal"),

	[PromptType.VoiceToxicityToast] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.VoiceToxicityToast"),

	[PromptType.VoiceToxicityFeedbackToast] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.ThanksForLettingUsKnow"),

	[PromptType.VoiceChatSuspendedTemporaryToast] = function(dateTime)
		return RobloxTranslator:FormatByKey("Feature.SettingsHub.Description.ChatWithVoiceDisabledUntil", {
			dateTime = dateTime,
		})
	end,
	[PromptType.VoiceConsentDeclinedToast] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.JoinVoiceLater"),

	[PromptType.VoiceConsentAcceptedToast] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.MuteAnyoneAnytime"),

	[PromptType.VoiceConsentModalV1] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.InExpVoiceUpsell1"),

	[PromptType.VoiceConsentModalV2] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.InExpVoiceUpsell2"),

	[PromptType.VoiceConsentModalV3] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.InExpVoiceUpsell2"),

	[PromptType.JoinedVoiceToast] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.DisconnectOrMute"),

	[PromptType.JoinVoiceSTUX] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.DisconnectOrMuteHere"),

	[PromptType.DevicePermissionsModal] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.AllowMicrophoneAccess"),

	[PromptType.VoiceDataConsentOptOutToast] = if GetFFlagEnableSeamlessVoiceDataConsentToast()
		then localization:Format("Feature.SettingsHub.Prompt.Subtitle.ThanksForVoiceData")
		else nil,

	[PromptType.UnifiedJoinVoiceToast] = RobloxTranslator:FormatByKey("Feature.Captures.Prompt.Subtitle.VoiceChatRecordingTrustedFriendsAgeGroup"),

	[PromptType.AgeCheckForVoiceToast] = localization:Format("Feature.SettingsHub.Prompt.Subtitle.GoToAccountInfo"),
	[PromptType.UpdateOnAutoJoinToast] = localization:Format("Feature.SettingsHub.Prompt.Subtitle.TalkAgeGroupTrustedFriendsUpdate"),
	[PromptType.VoiceChatSuspendedTemporaryBV2] = if GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2()
		then RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.TemporaryVoiceBan1V2")
		else nil,

	[PromptType.VoiceToxicityModalV2] = if GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2()
		then RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.VoiceToxicityModalV2")
		else nil,

	[PromptType.VoiceToxicityToastV2] = if GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2()
		then RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.VoiceToxicityToastV2")
		else nil,

	[PromptType.MicPermissionDenied] = getMicPermissionDeniedSubtitle,
	[PromptType.MicFirstUnmutePrivacy] = getMicFirstUnmutePrivacySubtitle,
}

if RunService:IsStudio() then
	titleTexts[PromptType.Place] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Place")
	titleTexts[PromptType.User] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.User")
	values[PromptType.Place] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.Place")
	values[PromptType.User] = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.User")
end

RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.Respect")
local formatted = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.FutureViolations")
local formatted2 = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.EffectiveUntil")
local formatted3 = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Understand")
local formatted4 = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.GotIt")
local formatted5 = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.IncorrectNudge")
local formatted6 = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.TemporaryVoiceBan2")
local formatted7 = if GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2()
	then RobloxTranslator:FormatByKey("Feature.SettingsHub.Action.Ok")
	else nil

local formatted8 = if GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2()
	then RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.TemporaryVoiceBan2V2")
	else nil

local formatted9 = if GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2()
	then RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.IncorrectNudgeV2")
	else nil

local function formatBannedUntilDate(absoluteSeconds: number) -- 2 equivalent calls inferred from this helper
	return DateTime.fromUnixTimestamp(absoluteSeconds):FormatLocalTime("l LT", LocalizationService.RobloxLocaleId)
end

local function PromptTypeIsBan(promptType) -- 3 equivalent calls inferred from this helper
	return promptType == PromptType.VoiceChatSuspendedPermanent
		or promptType == PromptType.VoiceChatSuspendedTemporary
		or promptType == PromptType.VoiceChatSuspendedTemporaryAvatarChat
		or promptType == PromptType.VoiceChatSuspendedTemporaryB
		or GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2()
			and promptType == PromptType.VoiceChatSuspendedTemporaryBV2
end

local function IsModalNudge(promptType) -- 3 equivalent calls inferred from this helper
	return promptType == PromptType.VoiceToxicityModal
		or GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2() and promptType == PromptType.VoiceToxicityModalV2
end

local function IsVoiceConsentModal(promptType): boolean -- 3 equivalent calls inferred from this helper
	return promptType == PromptType.VoiceConsentModalV1
		or promptType == PromptType.VoiceConsentModalV2
		or promptType == PromptType.VoiceConsentModalV3
end

local function IsDevicePermissionsModal(promptType): boolean -- 3 equivalent calls inferred from this helper
	return promptType == PromptType.DevicePermissionsModal
end

local function PromptTypeIsModal(promptType) -- 1 equivalent call inferred from this helper
	return PromptTypeIsBan(promptType) -- inferred equivalent call
		or IsModalNudge(promptType) -- inferred equivalent call
		or IsVoiceConsentModal(promptType) -- inferred equivalent call
		or IsDevicePermissionsModal(promptType) -- inferred equivalent call
end

local function PromptTypeIsVoiceConsent(promptType): boolean -- 1 equivalent call inferred from this helper
	return promptType == PromptType.VoiceConsentDeclinedToast or promptType == PromptType.VoiceConsentAcceptedToast
end

local function PromptTypeIsVoiceDataConsent(promptType): boolean -- 1 equivalent call inferred from this helper
	return promptType == PromptType.VoiceDataConsentOptOutToast
end

local function PromptTypeIsConnectDisconnectToast(promptType): boolean -- 2 equivalent calls inferred from this helper
	return promptType == PromptType.JoinVoice
		or promptType == PromptType.LeaveVoice
		or promptType == PromptType.UnifiedJoinVoiceToast
end

local function ShouldShowBannedUntil(promptType) -- 1 equivalent call inferred from this helper
	return promptType == PromptType.VoiceChatSuspendedTemporary
		or promptType == PromptType.VoiceChatSuspendedTemporaryAvatarChat
		or promptType == PromptType.VoiceChatSuspendedTemporaryToast
		or promptType == PromptType.VoiceChatSuspendedTemporaryB
		or GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2()
			and promptType == PromptType.VoiceChatSuspendedTemporaryBV2
end

local function ShouldShowSecondaryButton(promptType) -- 1 equivalent call inferred from this helper
	return promptType == PromptType.VoiceChatSuspendedTemporaryB
		or GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2()
			and promptType == PromptType.VoiceChatSuspendedTemporaryBV2
		or IsModalNudge(promptType) -- inferred equivalent call
end

local object = if FFlagAgeCheckJoinIntentUnmutes then setmetatable({}, { __mode = "k" }) else nil

local function getToastDurationSeconds(promptType: string) -- 1 equivalent call inferred from this helper
	local isVoiceToxicityToast = promptType == PromptType.VoiceToxicityToast
		or GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2() and promptType == PromptType.VoiceToxicityToastV2
	if isVoiceToxicityToast then
		return GetFIntVoiceToxicityToastDurationSeconds()
	elseif promptType == PromptType.JoinedVoiceToast then
		return GetFIntVoiceJoinM3ToastDurationSeconds()
	end
	return 3
end

local function promptSignalCallback(object2, promptType)
	if FFlagAgeCheckJoinIntentUnmutes and promptType == PromptType.MicFirstUnmutePrivacy then
		local voiceChatServiceManager = object2.props.VoiceChatServiceManager or object2
		local timeLeft = (object[voiceChatServiceManager] or 0) - os.clock()
		if timeLeft > 0 then
			task.delay(timeLeft, function()
				if not object2.isUnmounting then
					promptSignalCallback(object2, promptType)
				end
			end)
			return
		end
	end

	if PromptTypeIsBan(promptType) then -- inferred equivalent call
		if object2.props.Analytics then
			object2.props.Analytics:reportBanMessageEvent("Shown")
		end
		if object2.props.VoiceChatServiceManager then
			object2.props.VoiceChatServiceManager:reportBanMessage("Shown")
		end
	end

	if IsVoiceConsentModal(promptType) and object2.props.Analytics then -- inferred equivalent call
		local playSessionId = ""
		if rbxAnalyticsServiceExposePlaySessionId then
			playSessionId = RbxAnalyticsService:GetPlaySessionId()
		end
		object2.props.Analytics:reportInExpConsent(
			"shown",
			object2.props.VoiceChatServiceManager.inExpUpsellEntrypoint,
			game.GameId,
			game.PlaceId,
			playSessionId
		)
	end

	if IsDevicePermissionsModal(promptType) and object2.props.Analytics and object2.props.VoiceChatServiceManager then -- inferred equivalent call
		object2.props.Analytics:reportDevicePermissionsModalEvent(
			"Shown",
			object2.props.VoiceChatServiceManager:GetSessionId(),
			object2.props.VoiceChatServiceManager:GetInExpUpsellAnalyticsData()
		)
	end

	if promptType and promptType ~= PromptType.None then
		local toastTitle = titleTexts[promptType]
		local toastSubtitle = values[promptType]
		if
			PromptTypeIsConnectDisconnectToast(promptType) -- inferred equivalent call
			and object2.props.VoiceChatServiceManager
			and object2.props.VoiceChatServiceManager:HasSeamlessVoiceFeature("HideJoinToastSubtitle")
		then
			toastSubtitle = nil
		end

		local bannedUntil = object2.props.bannedUntil
		if FFlagVoiceChatBanDurationUseServerTime then
			bannedUntil = object2.props.bannedUntil and formatBannedUntilDate(object2.props.bannedUntil.absoluteSeconds) -- inferred equivalent call
		end

		if typeof(toastTitle) == "function" then
			toastTitle = toastTitle(bannedUntil)
		end

		if typeof(toastSubtitle) == "function" then
			toastSubtitle = toastSubtitle(bannedUntil)
		end

		local iconImage
		local fn
		local flag = false
		if getFFlagMicConsumerRegistry() and promptType == PromptType.MicPermissionDenied then
			iconImage = Images["icons/status/alert"]
			fn = function()
				local LinkingProtocol = require(CorePackages.Workspace.Packages.LinkingProtocol)
				local default = LinkingProtocol.LinkingProtocol.default
				local settingsRoute = LinkingProtocol.Enums.SettingsRoute
				local microphone = if settingsRoute then settingsRoute.Microphone else nil
				local success, result = default:supportsSwitchToSettingsApp(microphone):await()
				if success and result then
					default:switchToSettingsApp(microphone):catch(function() end)
				end
			end
		elseif getFFlagMicConsumerRegistry() and promptType == PromptType.MicFirstUnmutePrivacy then
			iconImage = Images["icons/controls/microphone"]
			fn = function()
				local LinkingProtocol = require(CorePackages.Workspace.Packages.LinkingProtocol)
				local default = LinkingProtocol.LinkingProtocol.default
				default:openURL("https://en.help.roblox.com/hc/articles/115004630823"):catch(function() end)
			end

			if FFlagMicPrivacyToastInformative then
				flag = true
			end
		elseif promptType == PromptType.UpdateOnAutoJoinToast then
			iconImage = Images["icons/controls/microphone"]
		elseif
			PromptTypeIsVoiceConsent(promptType) -- inferred equivalent call
			or promptType == PromptType.JoinedVoiceToast
			or promptType == PromptType.UnifiedJoinVoiceToast
		then
			iconImage = Images["icons/controls/publicAudioJoin"]
		elseif PromptTypeIsConnectDisconnectToast(promptType) then -- inferred equivalent call
			iconImage = Images["icons/actions/info"]
		elseif PromptTypeIsVoiceDataConsent(promptType) and GetFFlagEnableSeamlessVoiceDataConsentToast() then -- inferred equivalent call
			iconImage = nil
		else
			iconImage = Images["icons/status/alert"]
		end
		object2:setState({
			showPrompt = true,
			promptType = promptType,
			toastContent = {
				iconImage = iconImage,
				toastTitle = toastTitle,
				toastSubtitle = toastSubtitle,
				onActivated = if flag
					then nil
					else fn or function()
						if object2.props.onPrimaryActivated then
							object2.props.onPrimaryActivated()
						end
					end,
				onDismissed = function() end,
			},
		})
		if FFlagAgeCheckJoinIntentUnmutes then
			local voiceChatServiceManager = object2.props.VoiceChatServiceManager or object2
			object[voiceChatServiceManager] = os.clock() + 0.5 + getToastDurationSeconds(promptType) -- inferred equivalent call
		end
		if ShouldShowBannedUntil(promptType) then -- inferred equivalent call
			local banEnd

			if FFlagVoiceChatBanDurationUseServerTime then
				local v = GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2()
					and promptType == PromptType.VoiceChatSuspendedTemporaryBV2

				local v2 = promptType == PromptType.VoiceChatSuspendedTemporaryB or v
				local minutes = object2.props.bannedUntil.minutes
				local v3 = v2 and minutes >= 1 and minutes <= 60

				if v3 and v then
					banEnd = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.XMinuteSuspensionV2", {
						banDurationInMinutes = minutes,
					})
				elseif v3 then
					banEnd = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.XMinuteSuspension", {
						banDurationInMinutes = minutes,
					})
				else
					local formatted = formatBannedUntilDate(object2.props.bannedUntil.absoluteSeconds) -- inferred equivalent call
					banEnd = formatted2 .. " " .. formatted .. "."
				end
			else
				local formatted = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.XMinuteSuspension", {
					banDurationInMinutes = object2.props.bannedUntil,
				})
				local formatted10
				if GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2() then
					formatted10 = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.XMinuteSuspensionV2", {
						banDurationInMinutes = object2.props.bannedUntil,
					})
				end

				if promptType == PromptType.VoiceChatSuspendedTemporaryB then
					banEnd = formatted
				elseif
					GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2()
					and promptType == PromptType.VoiceChatSuspendedTemporaryBV2
				then
					banEnd = formatted10
				else
					banEnd = " " .. object2.props.bannedUntil .. "."
				end
			end
			object2:setState({ banEnd = banEnd })
		end
	else
		object2:setState({
			promptType = PromptType.None,
			toastContent = Roact.None,
		})
	end
end

local VoiceChatPromptFrame = Roact.PureComponent:extend("VoiceChatPromptFrame")
VoiceChatPromptFrame.validateProps = t.strictInterface({
	promptSignal = t.optional(t.RBXScriptSignal),
	errorText = t.optional(t.string),
	bannedUntil = t.optional(if FFlagVoiceChatBanDurationUseServerTime then t.interface({
		minutes = t.number,
		absoluteSeconds = t.number,
	}) else t.string),
	onContinueFunc = t.optional(t.callback),
	onPrimaryActivated = t.optional(t.callback),
	onSecondaryActivated = t.optional(t.callback),
	onReadyForSignal = t.optional(t.callback),
	Analytics = t.optional(t.table),
	VoiceChatServiceManager = t.optional(t.table),
	showNewContent = t.optional(t.boolean),
	showCheckbox = t.optional(t.boolean),
	showDataConsentToast = t.optional(t.boolean),
	policyMapper = t.optional(t.callback),
	appStyle = validateStyle,
	settingsAppAvailable = t.optional(t.boolean),
	UserInputService = t.optional(t.table),
	lastInput = t.optional(t.string),
})

function VoiceChatPromptFrame:init()
	self.promptStyle = {
		Theme = self.props.appStyle.Theme,
		Font = self.props.appStyle.Font,
	}

	self.state = {
		screenSize = Vector2.new(0, 0),
		promptType = PromptType.None,
		toastContent = nil,
		banEnd = "",
		showPrompt = true,
	}

	self.ref = if GetFFlagSupportGamepadNavInVoiceModals() then Roact.createRef() else nil

	if self.props.showNewContent then
		local titleText = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.MicUseSuspended")
		local formatted = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.TemporarySuspension2")
		titleTexts[PromptType.VoiceChatSuspendedTemporary] = titleText
		titleTexts[PromptType.VoiceChatSuspendedPermanent] = titleText
		values[PromptType.VoiceChatSuspendedTemporary] = formatted
	end

	function self.onScreenSizeChanged(guiObject)
		if self.state.screenSize ~= guiObject.AbsoluteSize then
			self:setState({ screenSize = guiObject.AbsoluteSize })
		end
	end

	function self.promptSignalCallback(promptType)
		promptSignalCallback(self, promptType)
	end

	function self.closeVoiceBanPrompt()
		self:setState({ showPrompt = false })
		if self.props.onContinueFunc then
			self.props.onContinueFunc()
		end
		ContextActionService:UnbindCoreAction("CloseVoiceBanPrompt")
		local flag = self.state.promptType == PromptType.VoiceChatSuspendedTemporaryB
		local v = GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2()
			and VoiceNudgeUseNewDACopy()
			and self.state.promptType == PromptType.VoiceChatSuspendedTemporaryBV2
		if defineFastFlag then
			if PromptTypeIsBan(self.state.promptType) and not flag and not v then -- inferred equivalent call
				if self.props.Analytics then
					self.props.Analytics:reportBanMessageEvent("Acknowledged")
				end
				if self.props.VoiceChatServiceManager then
					self.props.VoiceChatServiceManager:reportBanMessage("Acknowledged")
				end
			end
		elseif not flag and not v then
			if self.props.Analytics then
				self.props.Analytics:reportBanMessageEvent("Acknowledged")
			end
			if self.props.VoiceChatServiceManager then
				self.props.VoiceChatServiceManager:reportBanMessage("Acknowledged")
			end
		end
	end

	function self.checkInputStateForClosePrompt(_, userInputState, _)
		if userInputState == Enum.UserInputState.Begin then
			self.closeVoiceBanPrompt()
		end
	end

	function self.handlePrimayActivated()
		self.closeVoiceBanPrompt()
		if self.props.onPrimaryActivated then
			self.props.onPrimaryActivated()
		end
	end

	function self.handleSecondaryActivated()
		self.closeVoiceBanPrompt()
		if self.props.onSecondaryActivated then
			self.props.onSecondaryActivated()
		end
	end
end

function VoiceChatPromptFrame:render()
	local errorText = GetFFlagEnableVoicePromptReasonText() and self.props.errorText or nil
	local modalNudge = IsModalNudge(self.state.promptType) -- inferred equivalent call
	local isVoiceToxicityToast = self.state.promptType == PromptType.VoiceToxicityToast
		or GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2()
			and self.state.promptType == PromptType.VoiceToxicityToastV2

	local flag = self.state.promptType == PromptType.VoiceChatSuspendedTemporaryB
	local v = GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2()
		and VoiceNudgeUseNewDACopy()
		and self.state.promptType == PromptType.VoiceChatSuspendedTemporaryBV2
	local isVoiceToxicityModalV2 = GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2()
		and VoiceNudgeUseNewDACopy()
		and (
			self.state.promptType == PromptType.VoiceToxicityModalV2
			or self.state.promptType == PromptType.VoiceChatSuspendedTemporaryBV2
		)

	local voiceConsentModal = IsVoiceConsentModal(self.state.promptType) -- inferred equivalent call
	local devicePermissionsModal = GetFFlagShowDevicePermissionsModal()
		and IsDevicePermissionsModal(self.state.promptType) -- inferred equivalent call
	local y = Enum.AutomaticSize.Y
	local element

	if PromptTypeIsModal(self.state.promptType) then -- inferred equivalent call
		local toastTitle = self.state.toastContent.toastTitle
		local font = self.promptStyle.Font.Header1.Font
		local product = self.promptStyle.Font.Header1.RelativeSize * self.promptStyle.Font.BaseSize
		local y2 = GetTextSize(
			toastTitle,
			product,
			font,
			Vector2.new(325, math.huge),
			{ addTemporaryPadding = false }
		).Y
		local yOffset = 20 + y2

		local v2
		if
			FFlagVoiceChatBanDurationUseServerTime
			or flag
			or GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2() and v
		then
			v2 = self.state.banEnd
		else
			v2 = formatted2 .. self.state.banEnd
		end
		local text
		if self.state.banEnd ~= "" then
			text = "<b>" .. v2 .. "</b><br />" .. self.state.toastContent.toastSubtitle
		else
			text = self.state.toastContent.toastSubtitle .. self.state.banEnd
		end
		local text2 = errorText or text
		local bodyFont = self.promptStyle.Font.Body.Font
		local product2 = self.promptStyle.Font.Body.RelativeSize * self.promptStyle.Font.BaseSize
		local y3 = GetTextSize(
			text2,
			product2,
			bodyFont,
			Vector2.new(325, math.huge),
			{ addTemporaryPadding = false }
		).Y
		local yOffset2 = 20 + y3
		if flag or v then
			yOffset2 += 20
		end

		local text3
		if flag then
			text3 = formatted6
		elseif GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2() and v then
			text3 = formatted8
		else
			text3 = formatted
		end

		local y4 = GetTextSize(
			text3,
			product2,
			bodyFont,
			Vector2.new(325, math.huge),
			{ addTemporaryPadding = false }
		).Y
		local yOffset3 = 20 + y4

		local shouldShowSecondaryButton = ShouldShowSecondaryButton(self.state.promptType) -- inferred equivalent call

		local stop = if GetFFlagSupportGamepadNavInVoiceModals() then Enum.SelectionBehavior.Stop else nil
		local v3 = if GetFFlagSupportGamepadNavInVoiceModals() then true else nil

		local confirmButton = if defineFastFlag2
			then Roact.createElement("TextButton", {
				Size = UDim2.new(1, -5, 0, 48),
				LayoutOrder = 1,
				Text = if GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2() and VoiceNudgeUseNewDACopy() and v
					then formatted7
					elseif GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2() and modalNudge and VoiceNudgeUseNewDACopy() and self.state.promptType == PromptType.VoiceToxicityModalV2
					then formatted7
					elseif modalNudge then formatted4
					else formatted3,

				[Roact.Event.Activated] = self.handlePrimayActivated,
				[Roact.Event.MouseEnter] = function(guiObject)
					guiObject.BackgroundColor3 = color
				end,
				[Roact.Event.MouseLeave] = function(guiObject)
					guiObject.BackgroundColor3 = white
				end,
				Selectable = v3,
				BackgroundColor3 = white,
				BackgroundTransparency = 0,
				TextColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				AutoButtonColor = false,

				Font = Enum.Font.BuilderSansBold,
				TextSize = 20,
			}, {
				Corner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
			})
			else Roact.createElement(Button, {
				buttonType = ButtonType.PrimarySystem,
				layoutOrder = 1,
				size = UDim2.new(1, -5, 0, 48),
				text = if GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2() and VoiceNudgeUseNewDACopy() and v
					then formatted7
					elseif GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2() and modalNudge and VoiceNudgeUseNewDACopy() and self.state.promptType == PromptType.VoiceToxicityModalV2
					then formatted7
					elseif modalNudge then formatted4
					else formatted3,

				onActivated = self.handlePrimayActivated,
				Selectable = v3,
			})

		local inGameMenuInformationalDialog = Roact.createElement("ScreenGui", {
			DisplayOrder = 8,
			IgnoreGuiInset = true,
			OnTopOfCoreBlur = true,
			Enabled = self.state.showPrompt,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		}, {
			Overlay = Roact.createElement("TextButton", {
				AutoButtonColor = false,
				BackgroundColor3 = self.promptStyle.Theme.Overlay.Color,
				BackgroundTransparency = self.promptStyle.Theme.Overlay.Transparency,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 1, 0),
				Text = "",
			}),
			DialogMainFrame = Roact.createElement(UIBlox.Core.ImageSet.ImageSetLabel, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = Assets.Images.RoundedRect.Image,
				ImageColor3 = self.promptStyle.Theme.BackgroundUIDefault.Color,
				ImageTransparency = self.promptStyle.Theme.BackgroundUIDefault.Transparency,
				Position = UDim2.new(0.5, 0, 0.5, 0),
				ScaleType = Assets.Images.RoundedRect.ScaleType,
				Size = UDim2.new(
					0,
					365,
					0,
					55 + yOffset + 1 + yOffset2 + 14 + yOffset3 + 36 + 40
				),

				AutomaticSize = y,
				SliceCenter = Assets.Images.RoundedRect.SliceCenter,

				SelectionBehaviorDown = stop,
				SelectionBehaviorLeft = stop,
				SelectionBehaviorRight = stop,
				SelectionBehaviorUp = stop,
				SelectionGroup = v3,
				ref = if GetFFlagSupportGamepadNavInVoiceModals() then self.ref else nil,
			}, {
				Padding = Roact.createElement("UIPadding", {
					PaddingTop = UDim.new(0, 20),
					PaddingBottom = UDim.new(0, 20),
					PaddingLeft = UDim.new(0, 20),
					PaddingRight = UDim.new(0, 20),
				}),
				Layout = Roact.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				Icon = Roact.createElement(UIBlox.Core.ImageSet.ImageSetLabel, {
					Position = UDim2.fromScale(0.5, 0.5),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Image = self.state.toastContent.iconImage,
					Size = UDim2.new(0, 55, 0, 55),
					LayoutOrder = 1,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
				}),
				TitleTextContainer = Roact.createElement("Frame", {
					BackgroundTransparency = 1,
					LayoutOrder = 2,
					Size = UDim2.new(1, 0, 0, yOffset),
					AutomaticSize = y,
				}, {
					TitleText = Roact.createElement(UIBlox.App.Text.StyledTextLabel, {
						fontStyle = self.promptStyle.Font.Header1,
						colorStyle = self.promptStyle.Theme.SystemPrimaryDefault,
						textXAlignment = Enum.TextXAlignment.Center,
						size = UDim2.new(1, 0, 1, 0),
						text = toastTitle,
					}),
				}),
				Divider = Roact.createElement("Frame", {
					BackgroundColor3 = self.promptStyle.Theme.Divider.Color,
					BackgroundTransparency = self.promptStyle.Theme.Divider.Transparency,
					BorderSizePixel = 0,
					LayoutOrder = 3,
					Size = UDim2.new(0.8, 0, 0, 1),
				}),
				DividerSpaceContainer = Roact.createElement("Frame", {
					BackgroundTransparency = 1,
					LayoutOrder = 4,
					Size = UDim2.new(1, 0, 0, 7),
				}),
				BodyTextContainer = Roact.createElement("Frame", {
					BackgroundTransparency = 1,
					LayoutOrder = 5,
					Size = UDim2.new(1, 0, 0, yOffset2),
				}, {
					BodyText = Roact.createElement(UIBlox.App.Text.StyledTextLabel, {
						fontStyle = self.promptStyle.Font.Body,
						colorStyle = self.promptStyle.Theme.TextDefault,
						textXAlignment = Enum.TextXAlignment.Center,
						size = UDim2.new(1, 0, 1, 0),
						text = text2,
					}),
				}),
				TextSpaceContainer = Roact.createElement("Frame", {
					BackgroundTransparency = 1,
					LayoutOrder = 6,
					Size = UDim2.new(1, 0, 0, 7),
				}),
				SubBodyTextContainer = not modalNudge and Roact.createElement("Frame", {
					BackgroundTransparency = 1,
					LayoutOrder = 7,
					Size = UDim2.new(1, 0, 0, yOffset3),
					AutomaticSize = y,
				}, {
					BodyText = Roact.createElement(UIBlox.App.Text.StyledTextLabel, {
						fontStyle = self.promptStyle.Font.Body,
						colorStyle = self.promptStyle.Theme.TextDefault,
						textXAlignment = Enum.TextXAlignment.Center,
						size = UDim2.new(1, 0, 1, 0),
						text = text3,
					}),
				}),
				SpaceContainer2 = Roact.createElement("Frame", {
					BackgroundTransparency = 1,
					LayoutOrder = 8,
					Size = UDim2.new(1, 0, 0, 10),
				}),
				ButtonContainer = Roact.createElement("Frame", {
					BackgroundTransparency = 1,
					LayoutOrder = 9,
					Size = UDim2.new(1, 0, 0, 36),
					AutomaticSize = y,
				}, {
					Layout = Roact.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						Padding = UDim.new(0, 20),
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center,
					}),
					ConfirmButton = confirmButton,
					SecondaryButton = shouldShowSecondaryButton and Roact.createElement(UIBlox.App.Button.LinkButton, {
						layoutOrder = if defineFastFlag2 then 2 else 1,
						size = UDim2.new(1, -5, 0, 36),
						text = if isVoiceToxicityModalV2 then formatted9 else formatted5,
						colorStyleDefault = "TextMuted",
						colorStyleHover = "TextMuted",
						onActivated = self.handleSecondaryActivated,
					}),
				}),
			}),
		})

		if devicePermissionsModal then
			inGameMenuInformationalDialog = Roact.createElement(DevicePermissionsModal, {
				titleText = titleTexts[self.state.promptType],
				bodyText = values[self.state.promptType],
				handlePrimaryActivated = self.handlePrimayActivated,
				handleSecondaryActivated = self.handleSecondaryActivated,
				Analytics = self.props.Analytics,
				promptStyle = self.promptStyle,
				showPrompt = self.state.showPrompt,
				settingsAppAvailable = self.props.settingsAppAvailable,
				UserInputService =
					if self.props.UserInputService ~= nil then self.props.UserInputService else UserInputService,

				ref = if GetFFlagSupportGamepadNavInVoiceModals() then self.ref else nil,
			})
		end

		if voiceConsentModal then
			inGameMenuInformationalDialog = Roact.createElement(VoiceChatConsentModal, {
				titleText = titleTexts[self.state.promptType],
				bodyText = values[self.state.promptType],
				handlePrimaryActivated = self.handlePrimayActivated,
				handleSecondaryActivated = self.handleSecondaryActivated,
				Analytics = self.props.Analytics,
				showCheckbox = self.props.showCheckbox,
				promptStyle = self.promptStyle,
				showPrompt = self.state.showPrompt,
				ref = if GetFFlagSupportGamepadNavInVoiceModals() then self.ref else nil,
			})
		end

		element = Roact.createElement(Roact.Portal, { target = CoreGui }, {
			InGameMenuInformationalDialog = inGameMenuInformationalDialog,
		})
	elseif self.state.promptType == PromptType.JoinVoiceSTUX then
		element = Roact.createElement(VoiceChatTooltip, {
			titleText = titleTexts[self.state.promptType],
			subtitleText = values[self.state.promptType],
			promptStyle = self.promptStyle,
			showPrompt = self.state.showPrompt,
			onClose = function()
				self:setState({ showPrompt = false })
			end,
			onMenuOpen = self.hideOnMenuOpen,
		})
	else
		local toastDurationSeconds
		if isVoiceToxicityToast then
			toastDurationSeconds = GetFIntVoiceToxicityToastDurationSeconds()
		elseif self.state.promptType == PromptType.JoinedVoiceToast then
			toastDurationSeconds = GetFIntVoiceJoinM3ToastDurationSeconds()
		else
			toastDurationSeconds = 3
		end

		local show = self.state.showPrompt

		if
			self.state.promptType == PromptType.VoiceDataConsentOptOutToast
			and GetFFlagEnableSeamlessVoiceDataConsentToast()
		then
			show = if self.props.showDataConsentToast then self.props.showDataConsentToast else false
		end

		element = Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			[Roact.Change.AbsoluteSize] = self.onScreenSizeChanged,
		}, {
			Toast = self.state.promptType ~= PromptType.None and Roact.createElement(Toast, {
				duration =
					if isVoiceToxicityToast then GetFIntVoiceToxicityToastDurationSeconds() else toastDurationSeconds,
				toastContent = self.state.toastContent,
				show = show,
			}),
			EventConnection = self.props.promptSignal and Roact.createElement(ExternalEventConnection, {
				event = self.props.promptSignal,
				callback = self.promptSignalCallback,
			}),
		})
	end
	return element
end

function VoiceChatPromptFrame:didUpdate()
	if GetFFlagSupportGamepadNavInVoiceModals() then
		if self.props.lastInput == Responsive.Input.Directional then
			local value = self.ref:getValue()

			if self.state.showPrompt and value then
				GuiService:Select(value)
			end

			if not self.state.showPrompt and value then
				GuiService.SelectedCoreObject = nil
			end
		elseif GuiService.SelectedCoreObject then
			GuiService.SelectedCoreObject = nil
		end
	end
end

function VoiceChatPromptFrame:willUnmount()
	if FFlagAgeCheckJoinIntentUnmutes then
		self.isUnmounting = true
	end
end

function VoiceChatPromptFrame:didMount()
	if self.props.onReadyForSignal then
		self.props.onReadyForSignal()
	end
	ContextActionService:BindCoreAction(
		"CloseVoiceBanPrompt",
		self.checkInputStateForClosePrompt,
		false,
		Enum.KeyCode.ButtonA
	)
	ContextActionService:BindCoreAction(
		"CloseVoiceBanPrompt",
		self.checkInputStateForClosePrompt,
		false,
		Enum.KeyCode.ButtonB
	)
end

VoiceChatPromptFrame = InGameMenuPolicy.connect(function(p, _)
	return {
		showNewContent = p.getGameInfoShowChatFeatures(),
		showCheckbox = p.getDisplayCheckboxInVoiceConsent(),
		showDataConsentToast = p.getDisplayCheckboxInVoiceConsent() ~= nil and p.getDisplayCheckboxInVoiceConsent(),
	}
end)(VoiceChatPromptFrame)

local function WrappedVoiceChatPromptFrame(player)
	local appStyle = useStyle()
	local lastInput = if GetFFlagSupportGamepadNavInVoiceModals() then useLastInput() else nil
	return Roact.createElement(
		VoiceChatPromptFrame,
		Cryo.Dictionary.join(player, {
			appStyle = appStyle,
			lastInput = if GetFFlagSupportGamepadNavInVoiceModals() then lastInput else nil,
		})
	)
end
return function(props)
	return renderWithCoreScriptsStyleProvider({ Roact.createElement(WrappedVoiceChatPromptFrame, props) })
end