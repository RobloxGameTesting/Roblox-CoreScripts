local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")
local VoiceChatService = game:GetService("VoiceChatService")
local Workspace = game:GetService("Workspace")
local LocalizationService = game:GetService("LocalizationService")
local Promise = require(CorePackages.Packages.Promise)
local Roact = require(CorePackages.Packages.Roact)
local LuauPolyfill = require(CorePackages.Packages.LuauPolyfill)
local PermissionsProtocol = require(CorePackages.Workspace.Packages.PermissionsProtocol).PermissionsProtocol
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local NotificationService = game:GetService("NotificationService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local AppStorageService = game:GetService("AppStorageService")
local SocialUpsell = require(CorePackages.Workspace.Packages.SocialUpsell)
local default = require(CorePackages.Workspace.Packages.LoggingProtocol).default
local result = require(CorePackages.Workspace.Packages.CoreScriptsInitializer).CoreLogger:new(script.Name)

local AppUserLayers = require(CorePackages.Workspace.Packages.ExperimentLayers).AppUserLayers
local IXPServiceWrapper = require(CorePackages.Workspace.Packages.IxpServiceWrapper).IXPServiceWrapper

local VoiceChatCore = require(CorePackages.Workspace.Packages.VoiceChatCore)
local VoiceChat = require(CorePackages.Workspace.Packages.VoiceChat)

local default2 = VoiceChat.GlobalVoiceManager.default
local createVoiceRestrictionController = require(CorePackages.Workspace.Packages.VoiceChat.createVoiceRestrictionController)

local createVoiceRestrictionController_DEPRECATED = require(CorePackages.Workspace.Packages.VoiceChat.createVoiceRestrictionController_DEPRECATED)
local showLegacyVoiceRestriction = require(script.Parent.Helpers.showLegacyVoiceRestriction)
local showUFRVoiceRestriction = require(script.Parent.Helpers.showUFRVoiceRestriction)
local getActiveInterventionTimeoutEnd = require(script.Parent.Helpers.getActiveInterventionTimeoutEnd)
local getServerNow = require(script.Parent.Helpers.getServerNow)

local voiceInterventionReceivedSignal = require(CorePackages.Workspace.Packages.InterventionShared).Signals.voiceInterventionReceivedSignal
local constants = require(CorePackages.Workspace.Packages.InterventionShared).Utils.Constants

local FFlagVoiceChatBanDurationUseServerTime = require(script.Parent.Flags.FFlagVoiceChatBanDurationUseServerTime)

local FFlagProactiveVoiceRestrictionsUFR = require(CorePackages.Workspace.Packages.SharedFlags).FFlagProactiveVoiceRestrictionsUFR

local FFlagReactiveVoiceRestrictionsUFR = require(CorePackages.Workspace.Packages.SharedFlags).FFlagReactiveVoiceRestrictionsUFR

local FFlagProactiveVoiceRestrictionsUFRIXPExposure = require(script.Parent.Flags.FFlagProactiveVoiceRestrictionsUFRIXPExposure)

local GetFFlagDisableConsentModalForExistingUsers = require(script.Parent.Flags.GetFFlagDisableConsentModalForExistingUsers)

require(script.Parent.Flags.GetFFlagOnlyEnableJoinVoiceInVoiceEnabledUniverses)

local GetFFlagEnableUniveralVoiceToasts = require(RobloxGui.Modules.Flags.GetFFlagEnableUniveralVoiceToasts)
local GetFFlagEnableVoicePromptReasonText = require(RobloxGui.Modules.Flags.GetFFlagEnableVoicePromptReasonText)

local GetFFlagAvatarChatServiceEnabled = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagAvatarChatServiceEnabled
local GetFFlagVoiceChatServiceManagerUseAvatarChat = VoiceChatCore.Flags.GetFFlagVoiceChatServiceManagerUseAvatarChat
local GetFFlagNonVoiceFTUX = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagNonVoiceFTUX

local FFlagAgeCheckJoinIntentUnmutes = require(CorePackages.Workspace.Packages.SharedFlags).FFlagAgeCheckJoinIntentUnmutes

local GetFFlagJoinWithoutMicPermissions = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagJoinWithoutMicPermissions

local GetFIntVoiceReverseNudgeUXDisplayTimeSeconds = require(RobloxGui.Modules.Flags.GetFIntVoiceReverseNudgeUXDisplayTimeSeconds)

local rbxAnalyticsServiceExposePlaySessionId = game:GetEngineFeature("RbxAnalyticsServiceExposePlaySessionId")

local GetFFlagEnableSeamlessVoiceDataConsentToast = require(RobloxGui.Modules.Flags.GetFFlagEnableSeamlessVoiceDataConsentToast)

local GetFFlagSeamlessVoiceConsentToastPolicy = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagSeamlessVoiceConsentToastPolicy
local GetFFlagEnableFtuxExitOnMuteToggle = VoiceChatCore.Flags.GetFFlagEnableFtuxExitOnMuteToggle
local GetFFlagMicConsumerRegistry = VoiceChatCore.Flags.GetFFlagMicConsumerRegistry

local GetFFlagEnableVoiceChatMuteForVideoCaptures = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagEnableVoiceChatMuteForVideoCaptures

local GetFFlagEnableCrossExperienceVoiceCaptureMute = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagEnableCrossExperienceVoiceCaptureMute

local GetFFlagExpChatUseVoiceParticipantsStore = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagExpChatUseVoiceParticipantsStore

local fFlagDebugShowAudioDeviceInputDebugger = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagDebugShowAudioDeviceInputDebugger()
local GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2 = require(script.Parent.Flags.GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2)
local VoiceNudgeUseNewDACopy = require(script.Parent.Helpers.VoiceNudgeUseNewDACopy)

local defineFastFlag = game:DefineFastFlag("DebugSkipVoicePermissionCheck", false)
local defineFastFlag2 = game:DefineFastFlag("DebugSimulateConnectDisconnect", false)
local defineFastFlag3 = game:DefineFastFlag("DebugSkipSeamlessVoiceAPICheck", false)
local defineFastFlag4 = game:DefineFastFlag("FixSTUXShowingIncorrectly", false)
local duration = game:DefineFastInt("DebugConnectDisconnectInterval", 15)
local defineFastFlag5 = game:DefineFastFlag("DisablePermissionPromptDeeplink", false)
local defineFastFlag6 = game:DefineFastFlag("VoiceEndedCheckDisregardIdleState", false)
local defineFastFlag7 = game:DefineFastFlag("DisableLeaveToastInStudio", false)
local defineFastFlag8 = game:DefineFastFlag("EnableVerifiedCheckViaOverlay", false)
local GetFIntThrottleParticipantsUpdateMs = VoiceChatCore.Flags.GetFIntThrottleParticipantsUpdateMs

local defineFastString = game:DefineFastString("VoiceUIImprovementsIXPLayerName", "Voice.Exposure")

local defineFastString2 = game:DefineFastString("ThrottleParticipantsUpdateIXPLayerValue", "ThrottleParticipantsUpdate")

local defineFastFlag9 = game:DefineFastFlag("VoiceVolumeControlsGlobalVoiceVolumeSliderIxpExposure", false)

local defineFastString3 = game:DefineFastString(
	"VoiceVolumeControlsGlobalVoiceVolumeSliderIxpLayer",
	"Voice.VolumeControls"
)
local defineFastInt = game:DefineFastInt("SeamlessVoiceSTUXDisplayCount", 3)

local GetFFlagEnableInExpPhoneVoiceUpsellEntrypoints = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagEnableInExpPhoneVoiceUpsellEntrypoints

local GetFFlagShowDevicePermissionsModal = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagShowDevicePermissionsModal

local FFlagEnableRetryForLinkingProtocolFetch = require(CorePackages.Workspace.Packages.SharedFlags).FFlagEnableRetryForLinkingProtocolFetch
local defineFastFlag10 = game:DefineFastFlag("ShowJoinVoiceWhenDisconnectedV3", false)
local defineFastFlag11 = game:DefineFastFlag("EnableVoiceRewarmReArmV2", false)
local FFlagVoiceRewarmGrafanaMetrics = require(script.Parent.Flags.FFlagVoiceRewarmGrafanaMetrics)
local defineFastFlag12 = game:DefineFastFlag("VoiceConnectDisconnectGrafanaMetrics", false)

local FFlagVoiceVolumeControlsEnableVoiceChatVolumeSlider = require(RobloxGui.Modules.Settings.Flags.FFlagVoiceVolumeControlsEnableVoiceChatVolumeSlider)

local FFlagVoiceVolumeControlsEnableNotAudibleVoiceChatVolumeToast = require(script.Parent.Flags.FFlagVoiceVolumeControlsEnableNotAudibleVoiceChatVolumeToast)

local FFlagVoiceRewarmTelemetry = require(CorePackages.Workspace.Packages.SharedFlags).FFlagVoiceRewarmTelemetry
local defineFastFlag13 = game:DefineFastFlag("GuardVoiceInExpUpsellVariant", false)
local defineFastFlag14 = game:DefineFastFlag("AlwaysSetJoinVoiceButtonContext", false)

local _ = {
	FAE_UPSELL = "FaeUpsell",
	VOICE_FTUX = "VoiceFtux",
	REWARM = "Rewarm",
	AGE_CHECK_TOAST = "AgeCheckToast",
	PHONE_UPSELL = "PhoneUpsell",
	IN_EXP_UPSELL = "InExpUpsell",
}
local _ = {
	REJOIN_PREVIOUS_CHANNEL = "RejoinPreviousChannel",
	EXIT_FTUX = "ExitFtux",
	MIC_PERMISSION_PROMPT = "MicPermissionPrompt",
	FIRST_JOIN_SESSION = "FirstJoinSession",
	CONSENT_MODAL = "ConsentModal",
	AGE_CHECK_TOAST = "AgeCheckToast",
	PHONE_UPSELL = "PhoneUpsell",
	FAE_UPSELL = "FaeUpsell",
}

local GetFFlagIntegratePhoneUpsellJoinVoice = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagIntegratePhoneUpsellJoinVoice

local GetFFlagInExperiencePhoneUpsellNewCopy = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagInExperiencePhoneUpsellNewCopy

local GetFFlagCheckUniversePlaceBeforeSuspending = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagCheckUniversePlaceBeforeSuspending

local FIntLinkingProtocolFetchRetries = require(CorePackages.Workspace.Packages.SharedFlags).FIntLinkingProtocolFetchRetries

local FIntLinkingProtocolFetchTimeoutMS = require(CorePackages.Workspace.Packages.SharedFlags).FIntLinkingProtocolFetchTimeoutMS
local VoiceChat2 = require(CorePackages.Workspace.Packages.VoiceChat)
local Constants = VoiceChat2.Constants
local PostRecordUserSeenGeneralModal = VoiceChat2.AgeVerificationOverlay.PostRecordUserSeenGeneralModal
local VoiceChatConstants = require(RobloxGui.Modules.VoiceChat.Constants)
local VoiceChatPrompt = require(RobloxGui.Modules.VoiceChatPrompt.Components.VoiceChatPrompt)
local AudioDeviceInputDebugger = require(RobloxGui.Modules.VoiceChat.Components.AudioDeviceInputDebugger)
local PromptType = require(RobloxGui.Modules.VoiceChatPrompt.PromptType)
local GetUserSettings = VoiceChat2.GetUserSettings
local GetInformedOfBan = VoiceChat2.GetInformedOfBan
local PostInformedOfBan = VoiceChat2.PostInformedOfBan
local getCamMicPermissions = require(RobloxGui.Modules.Settings.getCamMicPermissions)
local BAN_REASON = VoiceChatConstants.BAN_REASON
local SeamlessVoiceStatus = require(RobloxGui.Modules.Settings.Enum.SeamlessVoiceStatus)
local UniversalAppPolicy = require(CorePackages.Workspace.Packages.UniversalAppPolicy)

local GetFFlagVoiceChatClientRewriteMasterLua = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagVoiceChatClientRewriteMasterLua

local Analytics = VoiceChatCore.Analytics

local HttpService = game:GetService("HttpService")
local HttpRbxApiService = game:GetService("HttpRbxApiService")

local BlockingUtility = require(CorePackages.Workspace.Packages.BlockingUtility)

local MicrophoneDevicePermissionsLogging = require(RobloxGui.Modules.Settings.Resources.MicrophoneDevicePermissionsLogging)

local AvatarChatService = if GetFFlagAvatarChatServiceEnabled() then game:GetService("AvatarChatService") else nil
local CaptureService = if GetFFlagEnableVoiceChatMuteForVideoCaptures() then game:GetService("CaptureService") else nil

local ExpChat = require(CorePackages.Workspace.Packages.ExpChat)

local linkingProtocolDefault = require(CorePackages.Workspace.Packages.LinkingProtocol).LinkingProtocol.default
local settingsRoute = require(CorePackages.Workspace.Packages.LinkingProtocol).Enums.SettingsRoute

local phoneUpsellController = if GetFFlagEnableInExpPhoneVoiceUpsellEntrypoints()
	then require(CorePackages.Workspace.Packages.PhoneUpsell).PhoneUpsellController
	else nil

local postPhoneUpsellDisplayed = if GetFFlagEnableInExpPhoneVoiceUpsellEntrypoints()
	then require(CorePackages.Workspace.Packages.PhoneUpsell).Http.Requests.PostPhoneUpsellDisplayed
	else nil

local CoreVoiceManager = VoiceChatCore.CoreVoiceManager
local VoiceChatCoreConstants = VoiceChatCore.Constants

local getOverlayStore = SocialUpsell.Overlay.getOverlayStore
local OverlayTypes = SocialUpsell.Overlay.OverlayTypes
local SocialUpsellType = SocialUpsell.Enum.SocialUpsellType
local enum = SocialUpsell.Analytics.Enum
local SocialExperiments = require(CorePackages.Workspace.Packages.SocialExperiments)
local FFlagTestDeviceForFAEUpsell = SocialExperiments.FFlagTestDeviceForFAEUpsell
local deviceMeetsRequirementsForFAE = SocialExperiments.deviceMeetsRequirementsForFAE

local enableMutedByLocalUser = game:GetEngineFeature("EnableMutedByLocalUser")

local FFlagEnablePartyVoiceChangersInLua = require(CorePackages.Workspace.Packages.SharedFlags).FFlagEnablePartyVoiceChangersInLua

local VoiceVolumeControlsEligibility = VoiceChatCore.VoiceVolumeControlsEligibility

local VOICE_STATE = Constants.VOICE_STATE
local VOICE_CHAT_DEVICE_TYPE = Constants.VOICE_CHAT_DEVICE_TYPE
local VOICE_CHAT_AVAILABILITY = Constants.VOICE_CHAT_AVAILABILITY
local MIN_VOICE_CHAT_API_VERSION = Constants.MIN_VOICE_CHAT_API_VERSION
local WATCHED_MESSAGE_TYPES = Constants.WATCHED_MESSAGE_TYPES
local PERMISSION_STATE = Constants.PERMISSION_STATE

local VOICE_JOIN_PROGRESS = VoiceChatCoreConstants.VOICE_JOIN_PROGRESS

local VoiceChatServiceManager = {
	available = nil,
	version = nil,
	participants = nil,
	recentUsersInteractionData = nil,
	permissionPromise = nil,
	canUseServicePromise = nil,
	localMuted = nil,
	isTalking = false,
	previousGroupId = nil,
	previousMutedState = nil,
	pendingDisconnectReason = nil,
	userEligible = false,
	HttpRbxApiService = HttpRbxApiService,
	NotificationService = NotificationService,
	runService = RunService,
	PermissionsService = PermissionsProtocol.default,
	communicationPermissionsResult = nil,
	VoiceJoinProgress = VOICE_JOIN_PROGRESS.Idle,
	VoiceJoinProgressChanged = Instance.new("BindableEvent"),
	participantJoined = Instance.new("BindableEvent"),
	participantLeft = Instance.new("BindableEvent"),
	participantsUpdate = Instance.new("BindableEvent"),
	muteChanged = Instance.new("BindableEvent"),
	muteAllChanged = Instance.new("BindableEvent"),
	attemptVoiceRejoin = Instance.new("BindableEvent"),
	showVoiceUI = Instance.new("BindableEvent"),
	hideVoiceUI = Instance.new("BindableEvent"),

	ageCheckEndedWithoutVoice = if FFlagAgeCheckJoinIntentUnmutes then Instance.new("BindableEvent") else nil,
	voiceUIVisible = false,
	mutedNonFriends = Instance.new("BindableEvent"),
	userAgencySelected = Instance.new("BindableEvent"),
	sendMuteEvent = nil,
	muteAll = false,
	mutedPlayers = {},
	talkingChanged = Instance.new("BindableEvent"),
	SignalREventTable = {},
	audioDevices = {},
	service = nil,
	previousSessionId = nil,
	voiceEnabled = false,
	VOICE_STATE = VOICE_STATE,
	permissionState = if GetFFlagJoinWithoutMicPermissions() then PERMISSION_STATE.IDLE else nil,
	isBanned = false,
	bannedUntil = nil,
	errorText = nil,
	BlockStatusChanged = nil,
	isInCall = false,
	callMutedState = false,
	banReason = nil,
	_mutedAnyone = false,
	VOICE_CHAT_DEVICE_TYPE = VOICE_CHAT_DEVICE_TYPE,
	getPermissionsFunction = getCamMicPermissions,
	AvatarChatService = AvatarChatService,
	inExpUpsellEntrypoint = nil,
	seamlessVoiceStatus = nil,
	isShowingFTUX = false,
	hideFTUXSignal = Instance.new("BindableEvent"),
	settingsAppAvailable = nil,
	hasLeftFTUX = false,
	deniedMicPermissions = nil,
	isInitialJoin = false,
	joinVoiceButtonContext = nil,
	hasReportedRewarmShown = false,
	pendingConnectionSource = nil,
	joinVoiceButtonConsequence = nil,
	CaptureService = CaptureService,
}

local set = LuauPolyfill.Set.new({
	"available",
	"participants",
	"recentUsersInteractionData",
	"permissionPromise",
	"canUseServicePromise",
	"localMuted",
	"isTalking",
	"previousGroupId",
	"previousMutedState",
	"userEligible",
	"sendMuteEvent",
	"mutedPlayers",
	"SignalREventTable",
	"audioDevices",
	"service",
	"previousSessionId",
	"voiceEnabled",
	"permissionState",
	"BlockStatusChanged",
	"isInCall",
	"callMutedState",

	"attemptVoiceRejoin",
	"VoiceJoinProgressChanged",
	"participantJoined",
	"participantLeft",
	"participantsUpdate",
	"muteChanged",
	"audioDeviceInputAdded",
	"talkingChanged",

	"canUseServiceResult",
})

set:add("_mutedAnyone")
set:add("muteAllChanged")

local v = {}
local voiceConsentModalVs = {
	[VoiceChatConstants.IN_EXP_UPSELL_VARIANT.VARIANT1] = PromptType.VoiceConsentModalV1,
	[VoiceChatConstants.IN_EXP_UPSELL_VARIANT.VARIANT2] = PromptType.VoiceConsentModalV2,
	[VoiceChatConstants.IN_EXP_UPSELL_VARIANT.VARIANT3] = PromptType.VoiceConsentModalV3,
}

function getIconSrc(p, p2)
	local text = p2 and p2 .. "/" or ""
	return "rbxasset://textures/ui/VoiceChat/" .. text .. p .. ".png"
end

function getIcon(p, p2: number?, p3)
	if p == VOICE_STATE.MUTED then
		return getIconSrc("Muted", p3)
	elseif p == VOICE_STATE.CONNECTING then
		return getIconSrc("Connecting", p3)
	elseif p == VOICE_STATE.INACTIVE then
		return getIconSrc("Blank", p3)
	elseif p == VOICE_STATE.TALKING then
		local v = math.floor(0.5 + 5 * (p2 or math.random())) * 20
		return p2 and getIconSrc("Unmuted" .. tostring(v), p3) or getIconSrc("Blank", p3)
	end
	return getIconSrc("Error", p3)
end

VoiceChatServiceManager.__index = VoiceChatServiceManager

function VoiceChatServiceManager:__index(key)
	if set:has(key) then
		return self.coreVoiceManager[key]
	end
	return rawget(VoiceChatServiceManager, key)
end

function VoiceChatServiceManager:__newindex(key, value)
	if set:has(key) then
		self.coreVoiceManager[key] = value
	else
		rawset(VoiceChatServiceManager, key, value)
	end
end

local function bind(dict, key) -- 8 equivalent calls inferred from this helper
	return function(...)
		return dict[key](dict, ...)
	end
end

local function getEnumName(items, value: number?) -- 5 equivalent calls inferred from this helper
	for k, item in items do
		if item == value then
			return k
		end
	end
	return nil
end

function VoiceChatServiceManager.new(
	coreVoiceManager,
	service,
	httpRbxApiService,
	permissionsService,
	blockStatusChanged,
	p,
	notificationService,
	getPermissionsFunction,
	avatarChatService,
	captureService
)
	local self = setmetatable({
		service = service,
		HttpRbxApiService = httpRbxApiService,
		NotificationService = notificationService,
		PermissionsService = permissionsService,
		BlockStatusChanged = blockStatusChanged,
		Analytics = Analytics.new(p),
		getPermissionsFunction = getPermissionsFunction or getCamMicPermissions,
		AvatarChatService = avatarChatService,
		SequenceNumbers = {},
		SignalREventTable = {},
		coreVoiceManager = coreVoiceManager,
		_mutedAnyone = false,
		CaptureService = captureService,
		voiceConnectEventReportedForActiveSession = false,
	}, VoiceChatServiceManager)

	if FFlagProactiveVoiceRestrictionsUFR then
		local fn
		if FFlagReactiveVoiceRestrictionsUFR then
			fn = createVoiceRestrictionController
		else
			fn = createVoiceRestrictionController_DEPRECATED
		end

		rawset(self, "voiceRestrictionController", fn({
			getSettings = function()
				return GetUserSettings(bind(self, "GetRequest")) or nil -- inferred equivalent call
			end,
			getInformedOfBan = function()
				local informedOfBan = GetInformedOfBan(bind(self, "GetRequest")) -- inferred equivalent call
				return if informedOfBan then informedOfBan.informedOfBan else nil
			end,
			showLegacyRestriction = function(settings, trigger, isCurrent)
				self.bannedUntil = settings.bannedUntil
				self.banReason = settings.banReason
				showLegacyVoiceRestriction({
					manager = self,
					settings = settings,
					trigger = trigger,
					isCurrent = isCurrent,
				})
			end,
			onError = function(message)
				self:_reportJoinFailed(message, Analytics.ERROR)
			end,
			showUFRRestriction = function(settings, _, onAcknowledgementSuccess)
				showUFRVoiceRestriction({
					manager = self,
					settings = settings,
					onAcknowledgementSuccess = onAcknowledgementSuccess,
				})
			end,
			getNow = if FFlagReactiveVoiceRestrictionsUFR then getServerNow else nil,
		}))
	end

	if FFlagProactiveVoiceRestrictionsUFR and FFlagReactiveVoiceRestrictionsUFR then
		rawset(
			self,
			"voiceInterventionConnection",
			voiceInterventionReceivedSignal:connect(function(p)
				self:_onUFRInterventionReceived(p)
			end)
		)
	end

	for _, watchedMessageType in WATCHED_MESSAGE_TYPES do
		self.SignalREventTable[watchedMessageType] = Instance.new("BindableEvent")
	end

	self.shouldThrottleParticipantUpdate = false
	self.participantsStateThrottleTime = 0
	self.lastParticipantsStateUpdate = 0
	self.lastStateUpdateCounter = 0
	self.reverseNudgeToxicUserRemovalCallbacks = {}
	if GetFIntThrottleParticipantsUpdateMs() > 0 then
		self.participantsStateThrottleTime = GetFIntThrottleParticipantsUpdateMs() / 1000
		local success, result2 = pcall(function()
			return IXPServiceWrapper:GetLayerData(defineFastString)
		end)
		if success and result2 and result2[defineFastString2] then
			self.shouldThrottleParticipantUpdate = true
		end
	end

	self.MuteStatusIcons = {
		MicOn = self:GetIcon("Unmuted0", "SpeakerLight"),
		MicOff = self:GetIcon("Muted", "SpeakerLight"),
		MicDisabled = self:GetIcon("Muted", "SpeakerLight"),
		Loading = self:GetIcon("Connecting", "SpeakerLight"),
		Error = self:GetIcon("Error", "SpeakerLight"),
	}

	self.PlayerMuteStatusIcons = {
		MicOn = self:GetIcon("Unmuted0", "MicLight"),
		MicOff = self:GetIcon("Muted", "MicLight"),
		MicDisabled = self:GetIcon("Muted", "MicLight"),
		Loading = self:GetIcon("Connecting", "MicLight"),
		Error = self:GetIcon("Error", "MicLight"),
	}

	local flag = false
	local eventConnection = self.attemptVoiceRejoin.Event:Connect(function()
		flag = true
	end)

	local voiceStore = if GetFFlagExpChatUseVoiceParticipantsStore() then ExpChat.Stores.GetVoiceStore(false) else nil

	self.coreVoiceManager:subscribe("GetPermissions", function(p, p2, p3, p4)
		local inExpUpsellEntrypoint = "VoiceChatServiceManager.requestMicPermission"
		if self.inExpUpsellEntrypoint ~= nil then
			inExpUpsellEntrypoint = self.inExpUpsellEntrypoint
		end
		self.getPermissionsFunction(p, p2, p3, inExpUpsellEntrypoint, p4)
	end)
	self.coreVoiceManager:subscribe("OnVoiceParticipantRemoved", function(p)
		if GetFFlagExpChatUseVoiceParticipantsStore() then
			voiceStore.handleVoiceParticipantRemoved(p)
		elseif ExpChat.Events.VoiceParticipantRemoved then
			ExpChat.Events.VoiceParticipantRemoved(tostring(p))
		end
	end)
	self.coreVoiceManager:subscribe("OnVoiceParticipantAdded", function(p)
		if GetFFlagExpChatUseVoiceParticipantsStore() then
			voiceStore.handleVoiceParticipantAdded(p)
		elseif ExpChat.Events.VoiceParticipantAdded then
			ExpChat.Events.VoiceParticipantAdded(tostring(p))
		end
	end)
	self.coreVoiceManager:subscribe("OnVoiceParticipantToggleMuted", function(p, p2)
		if ExpChat.Events.VoiceParticipantToggleMuted then
			ExpChat.Events.VoiceParticipantToggleMuted(tostring(p), p2)
		end
	end)
	self.coreVoiceManager:subscribe("OnUserAndPlaceCanUseVoiceResolved", function(data, p)
		self:_onUserAndPlaceCanUseVoiceResolved(data, p)
	end)
	if FFlagReactiveVoiceRestrictionsUFR then
		self.coreVoiceManager:subscribe("OnJoinAgeVerificationOverlayFetched", function(p)
			self:_onJoinAgeVerificationOverlayFetched(p)
		end)
	end
	self.coreVoiceManager:subscribe("OnRequestMicPermissionResolved", function()
		if GetFFlagEnableUniveralVoiceToasts() then
			if
				FFlagVoiceVolumeControlsEnableNotAudibleVoiceChatVolumeToast
				and FFlagVoiceVolumeControlsEnableVoiceChatVolumeSlider
			then
				return self:CheckAndShowNotAudiblePrompt():andThen(function()
					return self:ShowNotAudiblePromptVoiceChatVolume()
				end)
			end
			return self:CheckAndShowNotAudiblePrompt()
		end
	end)
	self.coreVoiceManager:subscribe("OnRequestMicPermissionRejected", function()
		if self:IsSeamlessVoice() then
			self.deniedMicPermissions = true
		end
		if GetFFlagEnableUniveralVoiceToasts() and not defineFastFlag then
			return self:CheckAndShowPermissionPrompt()
		end
	end)

	if GetFFlagMicConsumerRegistry() then
		self.coreVoiceManager:subscribe("OnMicPermissionDeniedToast", function()
			self:showPrompt("MicPermissionDenied")
		end)

		self.coreVoiceManager:subscribe("OnMicFirstUnmutePrivacy", function()
			self:showPrompt("MicFirstUnmutePrivacy")
		end)
	end

	if FFlagAgeCheckJoinIntentUnmutes then
		self.coreVoiceManager:subscribe("OnAgeCheckCompletedWithoutVoice", function()
			self:_applyJoinIntentWithoutVoice()
		end)
	end

	if fFlagDebugShowAudioDeviceInputDebugger then
		self.coreVoiceManager:subscribe("OnDevicePlayerChanged", function()
			self:UpdateAudioDeviceInputDebugger()
		end)
		self.coreVoiceManager:subscribe("OnDeviceActiveChanged", function()
			self:UpdateAudioDeviceInputDebugger()
		end)
		self.coreVoiceManager:subscribe("OnDeviceMuteChanged", function()
			self:UpdateAudioDeviceInputDebugger()
		end)
		if FFlagEnablePartyVoiceChangersInLua then
			self.coreVoiceManager:subscribe("OnVoiceChangerChanged", function()
				self:UpdateAudioDeviceInputDebugger()
			end)
		end
		self.coreVoiceManager:subscribe("OnPlayerMuted", function()
			self:UpdateAudioDeviceInputDebugger()
		end)
		self.coreVoiceManager:subscribe("OnAudioDeviceInputAdded", function()
			self:UpdateAudioDeviceInputDebugger()
		end)
		self.coreVoiceManager:subscribe("OnAudioDeviceInputRemoved", function()
			self:UpdateAudioDeviceInputDebugger()
		end)
		self.coreVoiceManager:subscribe("OnDeviceMutedByLocalUserChanged", function()
			self:UpdateAudioDeviceInputDebugger()
		end)
	end
	self.coreVoiceManager:subscribe("OnStateChanged", function(_, voiceChatState)
		MicrophoneDevicePermissionsLogging:setClientSessionId(self.coreVoiceManager:GetSessionId())

		if voiceChatState == Enum.VoiceChatState.Ended or voiceChatState == Enum.VoiceChatState.Failed then
			self.voiceConnectEventReportedForActiveSession = false
		end

		if
			voiceChatState == Enum.VoiceChatState.Joined
			and defineFastFlag9
			and VoiceVolumeControlsEligibility.isVoiceChatVolumeSliderVisible(
				true,
				game:GetService("VoiceChatService").UseNewAudioApi
			)
		then
			IXPServiceWrapper:LogFlagLinkedUserLayerExposure(defineFastString3)
		end

		if
			defineFastFlag10
			and defineFastFlag11
			and voiceChatState == Enum.VoiceChatState.Joined
			and self:ShouldRewarmUser()
		then
			self:ConsumeVoiceRewarm()
		end

		if
			voiceChatState == Enum.VoiceChatState.Joined
			and self:GetVoiceJoinProgress() == VOICE_JOIN_PROGRESS.Idle
			and not self.voiceConnectEventReportedForActiveSession
		then
			local connectDisconnectAnalyticsData = self:GetConnectDisconnectAnalyticsData()
			connectDisconnectAnalyticsData.connectionSource = VoiceChatConstants.VOICE_CONNECTION_SOURCE.AUTO_CONNECT
			self.pendingConnectionSource = nil
			self.Analytics:reportConnectDisconnectEvents("voiceConnectEvent", connectDisconnectAnalyticsData)
			if defineFastFlag12 then
				self.Analytics:reportVoiceConnected(
					getEnumName( -- inferred equivalent call
						VoiceChatConstants.VOICE_CONNECTION_SOURCE,
						connectDisconnectAnalyticsData.connectionSource
					)
				)
			end
			self.voiceConnectEventReportedForActiveSession = true
			flag = false
			eventConnection:Disconnect()
		end
		local isEnded = voiceChatState == Enum.VoiceChatState.Ended
		if isEnded then
			local connectDisconnectAnalyticsData = self:GetConnectDisconnectAnalyticsData()
			connectDisconnectAnalyticsData.disconnectReason = self.pendingDisconnectReason
				or VoiceChatConstants.VOICE_DISCONNECT_REASON.SYSTEM
			self.Analytics:reportConnectDisconnectEvents("voiceDisconnectReasonEvent", connectDisconnectAnalyticsData)
			if defineFastFlag12 then
				self.Analytics:reportVoiceDisconnected(
					getEnumName( -- inferred equivalent call
						VoiceChatConstants.VOICE_DISCONNECT_REASON,
						connectDisconnectAnalyticsData.disconnectReason
					)
				)
			end
			self.pendingDisconnectReason = nil
		end

		if
			isEnded
			and self.bannedUntil == nil
			and (not FFlagProactiveVoiceRestrictionsUFR or self:GetVoiceRestrictionState(false) == "normal")
		then
			if defineFastFlag7 and self.runService:IsStudio() then
				return
			end
			self:showPrompt(PromptType.LeaveVoice)
		end
	end)

	self.coreVoiceManager:subscribe("OnVoiceChatServiceInitialized", function()
		self:ShowVoiceUI()
		if defineFastFlag2 then
			result:debug("Simulating join voice")
			self:simulateVoiceConnectDisconnect()
		end

		if not self.coreVoiceManager.initializedPostSuspension then
			local success, result2 = pcall(function()
				return AppStorageService:GetItem(VoiceChatConstants.VOICE_WITH_TC_TOAST_KEY) == "true"
			end)

			local v = not success or result2
			if not v then
				self:showPrompt(PromptType.UpdateOnAutoJoinToast)
				pcall(function()
					AppStorageService:SetItem(VoiceChatConstants.VOICE_WITH_TC_TOAST_KEY, "true")
					AppStorageService:Flush()
				end)
			end
		end
	end)

	self.coreVoiceManager:subscribe("OnInitialJoinFailed", function()
		self:InitialJoinFailedPrompt()
	end)
	self.coreVoiceManager:subscribe("OnPlayerModerated", function()
		self.pendingDisconnectReason = VoiceChatConstants.VOICE_DISCONNECT_REASON.MODERATED
		self:ShowPlayerModeratedMessage()
	end)

	self.coreVoiceManager:subscribe("OnRetryRequested", function()
		self:showPrompt(PromptType.Retry)
	end)
	self.coreVoiceManager:subscribe("OnVoiceToxicityModal", function()
		result:debug("Showing Voice Toxicity Modal")

		if FFlagProactiveVoiceRestrictionsUFRIXPExposure then
			IXPServiceWrapper:LogFlagLinkedUserLayerExposure(AppUserLayers.VoiceUserIDLayer)
		end
		if FFlagProactiveVoiceRestrictionsUFR then
			showLegacyVoiceRestriction({
				manager = self,
				settings = nil,
				trigger = "toxicityModal",
				isCurrent = function(): boolean
					return true
				end,
			})
			return
		end

		if GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2() and VoiceNudgeUseNewDACopy() then
			self:showPrompt(PromptType.VoiceToxicityModalV2)
		else
			self:showPrompt(PromptType.VoiceToxicityModal)
		end
	end)
	self.coreVoiceManager:subscribe("OnVoiceToxicityToast", function()
		result:debug("Showing Voice Toxicity Toast")
		if GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2() and VoiceNudgeUseNewDACopy() then
			self:showPrompt(PromptType.VoiceToxicityToastV2)
		else
			self:showPrompt(PromptType.VoiceToxicityToast)
		end
	end)
	self.coreVoiceManager:subscribe("OnPermissionRequested", function()
		if GetFFlagShowDevicePermissionsModal() then
			self:showPrompt(PromptType.DevicePermissionsModal)
		else
			self:showPrompt(PromptType.Permission)
		end
	end)
	self.coreVoiceManager:subscribe("OnShowDataConsentToast", function()
		if GetFFlagEnableSeamlessVoiceDataConsentToast() then
			self:showDataConsentToast()
		end
	end)
	self.coreVoiceManager:subscribe("OnVoiceReverseNudgeIconColorChange", function(p)
		result:debug("Showing Reverse Nudge Icon Color Change")
		if ExpChat.Events.AddReverseNudgeToxicUser and ExpChat.Events.RemoveReverseNudgeToxicUser then
			self:AddReverseNudgeToxicUser(
				p.toxicUserId,
				ExpChat.Events.AddReverseNudgeToxicUser,
				ExpChat.Events.RemoveReverseNudgeToxicUser
			)
		end
	end)
	self.coreVoiceManager.setVoiceUIVisibility.Event:Connect(function(flag: boolean)
		if flag then
			self:ShowVoiceUI()
		else
			self:HideVoiceUI()
		end
	end)
	self.coreVoiceManager:subscribe("OnVoiceJoin", function()
		if GetFFlagNonVoiceFTUX() and self.hasLeftFTUX then
			self.hasLeftFTUX = false
			self:showJoinVoicePrompt()

			self.Analytics:reportConnectDisconnectEvents(
				"voiceConnectFtuxLeaveEvent",
				self:GetConnectDisconnectAnalyticsData()
			)
		elseif self:IsSeamlessVoice() then
			self:showJoinVoicePrompt()
			self:SetVoiceConnectCookieValue(true)
		else
			self:showPrompt(PromptType.VoiceConsentAcceptedToast)
		end

		if
			FFlagAgeCheckJoinIntentUnmutes
			and self.coreVoiceManager:ConsumeAgeCheckJoinIntent()
			and self.inExpUpsellEntrypoint ~= VoiceChatConstants.IN_EXP_UPSELL_ENTRYPOINTS.JOIN_VOICE
		then
			local micManager = self:GetMicManager()
			if micManager then
				micManager:SetMicActive(true)
			elseif self.localMuted == true then
				self:ToggleMic()
			end
		end

		if GetFFlagEnableVoiceChatMuteForVideoCaptures() and self.CaptureService:IsCapturingVideo() then
			if GetFFlagEnableCrossExperienceVoiceCaptureMute() then
				default2:MuteAll("Capture")
			else
				self:MuteAll(true, "Capture")
			end
			self:HideVoiceUI()
		end

		if flag then
			local connectDisconnectAnalyticsData = self:GetConnectDisconnectAnalyticsData()
			connectDisconnectAnalyticsData.connectionSource = self.pendingConnectionSource
			self.pendingConnectionSource = nil
			self.Analytics:reportConnectDisconnectEvents("voiceConnectEvent", connectDisconnectAnalyticsData)
			if defineFastFlag12 then
				self.Analytics:reportVoiceConnected(
					getEnumName( -- inferred equivalent call
						VoiceChatConstants.VOICE_CONNECTION_SOURCE,
						connectDisconnectAnalyticsData.connectionSource
					)
				)
			end
			self.voiceConnectEventReportedForActiveSession = true
			flag = false
			eventConnection:Disconnect()
		end
	end)
	return self
end

local function shorten(p): string -- 1 equivalent call inferred from this helper
	return "..." .. string.sub(tostring(p), -4)
end

function VoiceChatServiceManager:subscribe(p, p2)
	return self.coreVoiceManager:subscribe(p, p2)
end

function VoiceChatServiceManager:unsubscribe(p, p2)
	self.coreVoiceManager:unsubscribe(p, p2)
end

function VoiceChatServiceManager:_reportJoinFailed(p, err)
	return self.coreVoiceManager:_reportJoinFailed(p, err)
end

function VoiceChatServiceManager:_asyncInit()
	return self.coreVoiceManager:_asyncInit()
end

function VoiceChatServiceManager:asyncInit()
	return self.coreVoiceManager:asyncInit()
end

function VoiceChatServiceManager:CheckAudioInputExists()
	return self.coreVoiceManager:CheckAudioInputExists()
end

function VoiceChatServiceManager:getService()
	return self.service
end

function VoiceChatServiceManager:GetMicManager()
	return self.coreVoiceManager and self.coreVoiceManager.micManager or nil
end

function VoiceChatServiceManager:HasLocalVoiceDevice()
	return self.coreVoiceManager:HasLocalVoiceDevice()
end

function VoiceChatServiceManager:SubscribeToLocalAudioDeviceChanges(callback)
	self.coreVoiceManager:subscribe("OnLocalAudioDeviceChanged", callback)
end

function VoiceChatServiceManager:GetMutedAnyone()
	return self.coreVoiceManager:GetMutedAnyone()
end

function VoiceChatServiceManager:RecordGameSettingsOpened()
	self.coreVoiceManager:RecordGameSettingsOpened()
end

function VoiceChatServiceManager:ReportVoiceVolumeImpressionsIfNeeded()
	self.coreVoiceManager:ReportVoiceVolumeImpressionsIfNeeded()
end

function VoiceChatServiceManager:GetRequest(p, p2)
	return self.coreVoiceManager:GetRequest(p, p2)
end

function VoiceChatServiceManager:PostRequest(p, _, body)
	local success, result = pcall(function()
		local json = self.HttpRbxApiService:PostAsyncFullUrl(
			p,
			body,
			Enum.ThrottlingPriority.Default,
			Enum.HttpContentType.ApplicationJson,
			Enum.HttpRequestType.Players
		)
		return HttpService:JSONDecode(json)
	end)
	return success and result
end

function VoiceChatServiceManager:_GetShowAgeVerificationOverlay(seconds)
	return self.coreVoiceManager:_GetShowAgeVerificationOverlay(seconds)
end

function VoiceChatServiceManager:simulateVoiceConnectDisconnect()
	task.spawn(function()
		while true do
			task.wait(duration)
			if self.voiceUIVisible then
				result:debug("Hiding Voice")
				self:HideVoiceUI()
			else
				result:debug("Showing Voice")
				self:ShowVoiceUI()
			end
		end
	end)
end

function VoiceChatServiceManager:FetchAgeVerificationOverlay(seconds)
	return self.coreVoiceManager:FetchAgeVerificationOverlay(seconds)
end

function VoiceChatServiceManager:FetchPhoneVerificationUpsell(
	inExpPhoneUpsellIxpLayer: string,
	p: number?,
	flag: boolean?
)
	return self.coreVoiceManager:FetchPhoneVerificationUpsell(inExpPhoneUpsellIxpLayer, p, flag)
end

function VoiceChatServiceManager:RecordUserSeenModal(p: string)
	return PostRecordUserSeenGeneralModal(bind(self, "PostRequest"), p) -- inferred equivalent call
end

function VoiceChatServiceManager:checkAndUpdateSequence(p: string, p2: number)
	return self.coreVoiceManager:checkAndUpdateSequence(p, p2)
end

function VoiceChatServiceManager:onMissedSequence(p)
	return self.coreVoiceManager:onMissedSequence(p)
end

function VoiceChatServiceManager:watchSignalR()
	return self.coreVoiceManager:watchSignalR()
end

function VoiceChatServiceManager:voicePermissionGranted(p)
	return self.coreVoiceManager:voicePermissionGranted(p)
end

function VoiceChatServiceManager:GetSignalREvent(p)
	return self.coreVoiceManager:GetSignalREvent(p)
end

function VoiceChatServiceManager:avatarChatUserAndPlaceSettingsValueOfClientFeatures(p)
	return self.coreVoiceManager:avatarChatUserAndPlaceSettingsValueOfClientFeatures(p)
end

function VoiceChatServiceManager:resolveAvatarChatUserAndPlaceSettings()
	return self.coreVoiceManager:resolveAvatarChatUserAndPlaceSettings()
end

function VoiceChatServiceManager:EnableVoice()
	return self.coreVoiceManager:EnableVoice()
end

function VoiceChatServiceManager:_VoiceChatFirstTimeUX(object)
	local isTrue, v
	local success = pcall(function()
		local item = object:GetItem(VoiceChatConstants.SEAMLESS_VOICE_FTUX_KEY)
		local item2 = object:GetItem(VoiceChatConstants.SEAMLESS_VOICE_STUX_KEY)
		isTrue = item == "true"
		v = if item2 == nil then 0 else tonumber(item2)
	end)

	if not success then
		result:warning("Failed to read FTUX/STUX from AppStorage")
		return
	end

	result:trace("hasShownFTUX: {}. STUXCount: {}", isTrue, v)

	if not isTrue then
		result:debug("Showing FTUX")
		self.isShowingFTUX = true
		self.Analytics:reportConnectDisconnectEvents(
			"voiceConnectFtuxJoinEvent",
			self:GetConnectDisconnectAnalyticsData()
		)

		if GetFFlagNonVoiceFTUX() then
			ExpChat.Events.VoiceUIVisibilityChanged(true)
		else
			self:MuteAll(true, "FTUX")
			self.muteAllChanged.Event:Once(function()
				self:HideFTUX(object)
				self.Analytics:reportConnectDisconnectEvents(
					"voiceConnectFtuxLeaveEvent",
					self:GetConnectDisconnectAnalyticsData()
				)
			end)
			self.talkingChanged.Event:Once(function()
				self:HideFTUX(object)
			end)
			if GetFFlagEnableFtuxExitOnMuteToggle() then
				self.coreVoiceManager.onPlayerMuteToggled.Event:Once(function()
					self:HideFTUX(object)
				end)
			end
		end
	elseif defineFastInt > v and (not defineFastFlag4 or self:GetVoiceConnectCookieValue()) then
		result:debug("Showing STUX")
		self:showPrompt(PromptType.JoinVoiceSTUX)
		pcall(function()
			object:SetItem(VoiceChatConstants.SEAMLESS_VOICE_STUX_KEY, tostring(v + 1))
			object:Flush()
		end)
	end
end

function VoiceChatServiceManager:VoiceChatFirstTimeUX(object)
	if defineFastFlag4 and not self:verifyUniverseAndPlaceCanUseVoice() then
		result:debug("Universe/place is not voice enabled, do not run FTUX/STUX")
		return
	end

	if not defineFastFlag3 then
		local ageVerificationOverlay = self:FetchAgeVerificationOverlay()

		if
			type(ageVerificationOverlay) == "table"
			and ageVerificationOverlay.voiceSettings
			and ageVerificationOverlay.voiceSettings.seamlessVoiceStatus ~= VoiceChatConstants.SEAMLESS_VOICE_STATUS_ENABLED_NEW_USER
		then
			result:debug("User not eligible for FTUX/STUX")
			return
		end
	end
	local function startFTUX() -- 3 equivalent calls inferred from this helper
		result:debug("Starting FTUX")
		self:_VoiceChatFirstTimeUX(object)
	end
	if GetFFlagNonVoiceFTUX() then
		startFTUX() -- inferred equivalent call
	else
		self:asyncInit()
			:andThen(function()
				local stateChangedConnection

				if self.service.VoiceChatState and self.service.VoiceChatState == Enum.VoiceChatState.Joined then
					startFTUX() -- inferred equivalent call
				end

				stateChangedConnection = self.service.StateChanged:Connect(function(_, newState)
					if newState == Enum.VoiceChatState.Joined then
						startFTUX() -- inferred equivalent call
						stateChangedConnection:Disconnect()
					end
				end)
			end)
			:catch(function(err)
				result:trace("Failed to start FTUX: {}", err)
			end)
	end
end

function VoiceChatServiceManager:HideFTUX(object)
	self.isShowingFTUX = false
	self.hideFTUXSignal:Fire()
	pcall(function()
		object:SetItem(VoiceChatConstants.SEAMLESS_VOICE_FTUX_KEY, "true")
		object:Flush()
	end)
	if GetFFlagNonVoiceFTUX() then
		self.hasLeftFTUX = true
		self.attemptVoiceRejoin:Fire()
	end
	if not GetFFlagNonVoiceFTUX() then
		self:MuteAll(false, "FTUX")
		self:showPrompt(PromptType.JoinedVoiceToast)
	end
end

function VoiceChatServiceManager:_onUserAndPlaceCanUseVoiceResolved(data, userId)
	self.bannedUntil = nil
	if data and data.isBanned then
		if FFlagProactiveVoiceRestrictionsUFRIXPExposure then
			IXPServiceWrapper:LogFlagLinkedUserLayerExposure(AppUserLayers.VoiceUserIDLayer)
		end
		if FFlagProactiveVoiceRestrictionsUFR then
			self.voiceRestrictionController.check("gameJoin", data)
			return
		end

		local informedOfBan = GetInformedOfBan(bind(self, "GetRequest")) -- inferred equivalent call
		if informedOfBan and not informedOfBan.informedOfBan then
			if
				GetFFlagAvatarChatServiceEnabled()
				and GetFFlagVoiceChatServiceManagerUseAvatarChat()
				and data.bannedUntil == nil
			then
				self:ShowPlayerModeratedMessage()
			elseif data.bannedUntil == nil then
				self:showPrompt(PromptType.VoiceChatSuspendedPermanent)
			else
				self.bannedUntil = data.bannedUntil
				if data.banReason == BAN_REASON.NUDGE_V3 then
					if GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2() and VoiceNudgeUseNewDACopy() then
						self:showPrompt(PromptType.VoiceChatSuspendedTemporaryBV2)
					else
						self:showPrompt(PromptType.VoiceChatSuspendedTemporaryB)
					end
				else
					self:showPrompt(PromptType.VoiceChatSuspendedTemporary)
				end
			end
		end

		if informedOfBan and informedOfBan.informedOfBan then
			self:ShowPlayerModeratedMessage(true)
		end
	elseif self.runService:IsStudio() and data and not data.isVoiceEnabled then
		self:showPrompt(PromptType.User)
	elseif self.runService:IsStudio() and userId and not userId.isPlaceEnabledForVoice then
		self:showPrompt(
			PromptType.Place,
			GetFFlagEnableVoicePromptReasonText() and table.concat(userId.reasons or {}, "") or nil
		)
	end
end

function VoiceChatServiceManager:_onJoinAgeVerificationOverlayFetched(p)
	local voiceSettings = if type(p) == "table" then p.voiceSettings else nil
	if
		not voiceSettings
		or voiceSettings.isBanned
		or voiceSettings.banReason ~= BAN_REASON.UFR_UNACKNOWLEDGED_EXPIRED
	then
		return
	end

	if FFlagProactiveVoiceRestrictionsUFRIXPExposure then
		IXPServiceWrapper:LogFlagLinkedUserLayerExposure(AppUserLayers.VoiceUserIDLayer)
	end
	if FFlagProactiveVoiceRestrictionsUFR then
		self.voiceRestrictionController.showPendingAcknowledgement(voiceSettings)
	end
end

function VoiceChatServiceManager:ChangeVoiceJoinProgress(p)
	return self.coreVoiceManager:ChangeVoiceJoinProgress(p)
end

function VoiceChatServiceManager:GetVoiceJoinProgress()
	return self.coreVoiceManager.VoiceJoinProgress
end

function VoiceChatServiceManager:UserOnlyEligibleForVoice()
	return self.coreVoiceManager:UserOnlyEligibleForVoice()
end

function VoiceChatServiceManager:UserOnlyEligibleForVoiceViaOverlay()
	return self.coreVoiceManager:UserOnlyEligibleForVoiceViaOverlay()
end

function VoiceChatServiceManager:UserVoiceEnabled()
	return self.coreVoiceManager:UserVoiceEnabled()
end

function VoiceChatServiceManager:UserInInExperienceUpsellTreatment()
	return self.coreVoiceManager:UserInInExperienceUpsellTreatment()
end

function VoiceChatServiceManager:UserEligibleForInExperienceUpsell()
	return self.coreVoiceManager:UserEligibleForInExperienceUpsell()
end

function VoiceChatServiceManager:ShowInExperienceVoiceUpsell(inExpUpsellEntrypoint: string)
	local ageVerificationOverlay = self:FetchAgeVerificationOverlay()
	if defineFastFlag13 and type(ageVerificationOverlay) ~= "table" then
		return
	end

	local showVoiceInExperienceUpsellVariant = ageVerificationOverlay.showVoiceInExperienceUpsellVariant

	self:SetInExpUpsellEntrypoint(inExpUpsellEntrypoint)

	local inExpUpsellPrompt = self:GetInExpUpsellPromptFromEnum(showVoiceInExperienceUpsellVariant)
	self:showPrompt(inExpUpsellPrompt)
end

function VoiceChatServiceManager:ShowInExperiencePhoneVoiceUpsell(
	inExpUpsellEntrypoint: string,
	inExpPhoneUpsellIxpLayer: string
)
	self:SetInExpUpsellEntrypoint(inExpUpsellEntrypoint)

	phoneUpsellController.openPhoneUpsell({
		origin = "inExperience",
		eventContext = "verificationUpsell",
		entryConfig = {
			titleKey = "Feature.VerificationUpsell.Heading.UnlockVoiceChat",
			descriptionKey = "Feature.VerificationUpsell.Description.UnlockVoiceChatBody",
			buttonKey = GetFFlagInExperiencePhoneUpsellNewCopy() and "Feature.AccountSettings.Action.Verify"
				or "Feature.VerificationUpsell.Action.AddPhoneNumber",

			extraButtonConfig = { extraButtonKey = "Feature.VerificationUpsell.Action.NotNow" },
			legalTextKey = "Feature.VerificationUpsell.Description.VoiceLegalDisclaimer2",
		},

		onSuccessBeforeToast = function()
			self.coreVoiceManager:DisablePhoneVerificationUpsell()
			postPhoneUpsellDisplayed(bind(self, "PostRequest"), inExpPhoneUpsellIxpLayer, os.time(), false) -- inferred equivalent call
		end,
		onSuccess = function()
			if self.pendingConnectionSource == nil then
				self.pendingConnectionSource = VoiceChatConstants.VOICE_CONNECTION_SOURCE.IN_EXPERIENCE
			end
			self:EnableVoice()
		end,
		closeUpsell = function()
			if inExpUpsellEntrypoint ~= VoiceChatConstants.IN_EXP_UPSELL_ENTRYPOINTS.JOIN_VOICE then
				self:showPrompt(PromptType.VoiceConsentDeclinedToast)
			end
			postPhoneUpsellDisplayed(bind(self, "PostRequest"), inExpPhoneUpsellIxpLayer, os.time(), true) -- inferred equivalent call
		end,
	})
end

function VoiceChatServiceManager:DisablePhoneVerificationUpsell()
	self.coreVoiceManager:DisablePhoneVerificationUpsell()
end

function VoiceChatServiceManager:SetInExpUpsellEntrypoint(inExpUpsellEntrypoint: string)
	self.inExpUpsellEntrypoint = inExpUpsellEntrypoint
end

function VoiceChatServiceManager:userAndPlaceCanUseVoice()
	return self.coreVoiceManager:userAndPlaceCanUseVoice()
end

function VoiceChatServiceManager:verifyUniverseAndPlaceCanUseVoice()
	return self.coreVoiceManager:verifyUniverseAndPlaceCanUseVoice()
end

function VoiceChatServiceManager:GetVoiceConnectCookieValue()
	return self.coreVoiceManager:GetVoiceConnectCookieValue()
end

function VoiceChatServiceManager:GetVoiceConnectCookie()
	return self.coreVoiceManager:GetVoiceConnectCookie()
end

function VoiceChatServiceManager:SetVoiceConnectCookieValue(voiceConnectCookieValue: boolean)
	return self.coreVoiceManager:SetVoiceConnectCookieValue(voiceConnectCookieValue)
end

function VoiceChatServiceManager:GetVoiceRewarmCookie()
	return self.coreVoiceManager:GetVoiceRewarmCookie()
end

function VoiceChatServiceManager:SetVoiceRewarmCookie(voiceRewarmCookie: string)
	self.coreVoiceManager:SetVoiceRewarmCookie(voiceRewarmCookie)
end

function VoiceChatServiceManager:ShouldRewarmUser()
	return self.coreVoiceManager:ShouldRewarmUser()
end

function VoiceChatServiceManager:ConsumeVoiceRewarm()
	self.coreVoiceManager:ConsumeVoiceRewarm()
end

function VoiceChatServiceManager:SetNewUserFTUXCookieValue(newUserFTUXCookieValue: boolean)
	return self.coreVoiceManager:SetNewUserFTUXCookieValue(newUserFTUXCookieValue)
end

function VoiceChatServiceManager:ShowPlayerModeratedMessage(flag: boolean?)
	if FFlagProactiveVoiceRestrictionsUFRIXPExposure then
		IXPServiceWrapper:LogFlagLinkedUserLayerExposure(AppUserLayers.VoiceUserIDLayer)
	end
	if FFlagProactiveVoiceRestrictionsUFR then
		self.voiceRestrictionController.check("removedFromVoice")
		return
	end

	local userSettings = GetUserSettings(bind(self, "GetRequest")) -- inferred equivalent call
	if not userSettings or not userSettings.isBanned then
		self:_reportJoinFailed("PlayerModeratedBadState", Analytics.ERROR)
		return
	end
	self.banReason = userSettings.banReason
	if userSettings.bannedUntil == nil then
		self:showPrompt(PromptType.VoiceChatSuspendedPermanent)
	else
		self.bannedUntil = userSettings.bannedUntil

		if flag then
			self:showPrompt(PromptType.VoiceChatSuspendedTemporaryToast)
		elseif self.banReason == BAN_REASON.NUDGE_V3 then
			if GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2() and VoiceNudgeUseNewDACopy() then
				self:showPrompt(PromptType.VoiceChatSuspendedTemporaryBV2)
			else
				self:showPrompt(PromptType.VoiceChatSuspendedTemporaryB)
			end
		else
			self:showPrompt(PromptType.VoiceChatSuspendedTemporary)
		end
	end
end

function VoiceChatServiceManager:GetVoiceRestrictionState(p)
	return self.voiceRestrictionController.getPresentationState(p)
end

function VoiceChatServiceManager:ShowVoiceRestriction()
	self.voiceRestrictionController.check("micTap")
end

function VoiceChatServiceManager:_onUFRInterventionReceived(p)
	if p.type ~= constants.NotificationDialogType.Timeout then
		return
	end

	local activeInterventionTimeoutEnd, v = getActiveInterventionTimeoutEnd(p, getServerNow())
	if not activeInterventionTimeoutEnd then
		return
	end

	self.pendingDisconnectReason = VoiceChatConstants.VOICE_DISCONNECT_REASON.MODERATED
	self.voiceRestrictionController.applyUFRTimeout(v)
	self.coreVoiceManager:LeaveVoiceForRestriction()
end

function VoiceChatServiceManager:CheckCallState()
	return self.coreVoiceManager:CheckCallState()
end

function VoiceChatServiceManager:ShowVoiceChatLoadingMessage()
	self:showPrompt(PromptType.VoiceLoading)
end

function VoiceChatServiceManager:requestMicPermission()
	return self.coreVoiceManager:requestMicPermission()
end

function VoiceChatServiceManager:canUseServiceAsync()
	return self.coreVoiceManager:canUseServiceAsync()
end

function VoiceChatServiceManager:canUseService()
	if self.available ~= nil or not game:GetEngineFeature("VoiceChatSupported") then
		return false
	end
	local success, result = pcall(function()
		local asyncFullUrl = HttpRbxApiService:GetAsyncFullUrl(
			"https://voice.roblox.com/v1/settings",
			Enum.ThrottlingPriority.Default,
			Enum.HttpRequestType.Players
		)
		return HttpService:JSONDecode(asyncFullUrl)
	end)
	local isVoiceEnabled = success and result.isVoiceEnabled

	if not isVoiceEnabled then
		self.available = VOICE_CHAT_AVAILABILITY.UserNotAvailable
	end
	return isVoiceEnabled
end

function VoiceChatServiceManager:ensureInitialized(p)
	return self.coreVoiceManager:ensureInitialized(p)
end

function VoiceChatServiceManager:GetSessionId()
	return self.coreVoiceManager:GetSessionId()
end

function VoiceChatServiceManager:GetChannelId()
	return self.coreVoiceManager:GetChannelId()
end

function VoiceChatServiceManager:JoinWithVoiceMuteData(p)
	return self.coreVoiceManager:JoinWithVoiceMuteData(p)
end

function VoiceChatServiceManager:calculateBanDuration(seconds: number, seconds2: number): number
	return math.ceil((seconds2 - seconds) / 60)
end

function VoiceChatServiceManager:getBanEnd(now: number, absoluteSeconds: number)
	return {
		minutes = self:calculateBanDuration(now, absoluteSeconds),
		absoluteSeconds = absoluteSeconds,
	}
end

function VoiceChatServiceManager:ShowVoiceUI()
	self.voiceUIVisible = true
	self.showVoiceUI:Fire()

	if ExpChat.Events.VoiceUIVisibilityChanged then
		ExpChat.Events.VoiceUIVisibilityChanged(true)
	end
end

function VoiceChatServiceManager:HideVoiceUI()
	self.voiceUIVisible = false
	self.hideVoiceUI:Fire()

	if ExpChat.Events.VoiceUIVisibilityChanged then
		ExpChat.Events.VoiceUIVisibilityChanged(false)
	end
end

function VoiceChatServiceManager:createPromptInstance(onReadyForSignal, p)
	if self.promptSignal then
		self.promptSignal:Destroy()
		self.promptSignal = nil
	end
	self.promptSignal = Instance.new("BindableEvent")
	local errorText
	if GetFFlagEnableVoicePromptReasonText() then
		errorText = self.errorText
	end

	local v = p == PromptType.VoiceChatSuspendedTemporaryB
	if GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2() then
		v = v or p == PromptType.VoiceChatSuspendedTemporaryBV2
	end

	local bannedUntil = if FFlagVoiceChatBanDurationUseServerTime then nil else ""

	if self.bannedUntil ~= nil then
		if FFlagVoiceChatBanDurationUseServerTime then
			bannedUntil = self:getBanEnd(Workspace:GetServerTimeNow(), self.bannedUntil.Seconds)
		elseif v then
			local banDuration = self:calculateBanDuration(DateTime.now().UnixTimestamp, self.bannedUntil.Seconds)
			bannedUntil = tostring(banDuration)
		else
			bannedUntil = DateTime.fromUnixTimestamp(self.bannedUntil.Seconds)
				:FormatLocalTime("l LT", LocalizationService.RobloxLocaleId)
		end
	end

	local isVoiceToxicityModal = p == PromptType.VoiceToxicityModal
		or p == PromptType.VoiceToxicityToast
		or GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2()
			and (p == PromptType.VoiceToxicityModalV2 or p == PromptType.VoiceToxicityToastV2)

	local isVoiceConsentModalV1 = p == PromptType.VoiceConsentModalV1
		or p == PromptType.VoiceConsentModalV2
		or p == PromptType.VoiceConsentModalV3

	local v2 = false
	local v3
	if
		GetFFlagShowDevicePermissionsModal()
		and p == PromptType.DevicePermissionsModal
		and self.settingsAppAvailable == nil
	then
		if FFlagEnableRetryForLinkingProtocolFetch then
			for _ = 0, FIntLinkingProtocolFetchRetries do
				local thread = task.spawn(function()
					v2, v3 = linkingProtocolDefault:supportsSwitchToSettingsApp(settingsRoute.Microphone):await()
				end)
				task.wait(FIntLinkingProtocolFetchTimeoutMS / 1000)
				task.cancel(thread)

				if v3 ~= nil then
					break
				end
			end
		else
			v2, v3 = linkingProtocolDefault:supportsSwitchToSettingsApp(settingsRoute.Microphone)
				:await()
		end

		self.settingsAppAvailable = v2 and v3
	end

	self.voiceChatPromptInstance = Roact.mount(
		Roact.createElement(VoiceChatPrompt, {
			Analytics = Analytics.new(),
			promptSignal = self.promptSignal.Event,
			bannedUntil = bannedUntil,
			policyMapper = self.policyMapper,
			errorText = errorText,
			onReadyForSignal = onReadyForSignal,
			VoiceChatServiceManager = self,
			settingsAppAvailable = self.settingsAppAvailable ~= nil and self.settingsAppAvailable,
			onContinueFunc = if p == PromptType.VoiceChatSuspendedTemporary or v
				then function()
					PostInformedOfBan(bind(self, "PostRequest"), true) -- inferred equivalent call
				end
				elseif isVoiceToxicityModal then function()
					self.Analytics:reportClosedNudge(self:GetNudgeAnalyticsData())
				end
				elseif isVoiceConsentModalV1 then function()
					self:RecordUserSeenModal(VoiceChatConstants.MODAL_IDS.IN_EXP_UPSELL)
				end
				else nil,

			onPrimaryActivated = if isVoiceToxicityModal then function()
					self.Analytics:reportAcknowledgedNudge(self:GetNudgeAnalyticsData())
				end
				elseif not defineFastFlag5 and GetFFlagJoinWithoutMicPermissions() and p == PromptType.Permission
				then function()
					local microphone = settingsRoute.Microphone

					local success = linkingProtocolDefault:supportsSwitchToSettingsApp(microphone):await()
					result:debug("Settings app available: {}", success)
					if success then
						result:debug("Switching to settings app")
						linkingProtocolDefault:switchToSettingsApp(microphone)
							:andThen(function()
								result:debug("Successfully switched to settings app")
							end)
							:catch(function()
								result:error("Error switching to settings app")
							end)
					else
						result:debug("Current platform does not support switching to settings app")
					end
				end
				elseif GetFFlagJoinWithoutMicPermissions() and GetFFlagShowDevicePermissionsModal() and p == PromptType.DevicePermissionsModal
				then function()
					result:debug("Settings app available: {}", self.settingsAppAvailable)
					self.Analytics:reportDevicePermissionsModalEvent(
						self.settingsAppAvailable and "OpenedSettings" or "Acknowledged",
						self:GetSessionId(),
						self:GetInExpUpsellAnalyticsData()
					)

					if self.settingsAppAvailable then
						result:debug("Switching to settings app")
						linkingProtocolDefault:switchToSettingsApp(settingsRoute.Microphone)
							:andThen(function()
								result:debug("Successfully switched to settings app")
							end)
							:catch(function()
								result:error("Error switching to settings app")
							end)
					else
						result:debug("Current platform does not support switching to settings app")
					end
				end
				elseif v then function()
					self:reportBanMessage("Understood")
					self.Analytics:reportBanMessageEvent("Understood")
				end
				elseif isVoiceConsentModalV1 then function()
					self.Analytics:reportInExpConsent(
						"accepted",
						self.inExpUpsellEntrypoint,
						self:GetInExpUpsellAnalyticsData()
					)
					if self.pendingConnectionSource == nil then
						self.pendingConnectionSource = VoiceChatConstants.VOICE_CONNECTION_SOURCE.IN_EXPERIENCE
					end
					self:EnableVoice()
				end
				else nil,

			onSecondaryActivated = if p == PromptType.VoiceToxicityModal or GetFFlagVoiceChatDisruptiveVoiceNudgeEnableVariant2() and p == PromptType.VoiceToxicityModalV2
				then function()
					self:ShowVoiceToxicityFeedbackToast()
					self.Analytics:reportDeniedNudge(self:GetNudgeAnalyticsData())
				end
				elseif isVoiceToxicityModal then function()
					self.Analytics:reportDeniedNudge(self:GetNudgeAnalyticsData())
				end
				elseif v then function()
					self:ShowVoiceToxicityFeedbackToast()
					self:reportBanMessage("Denied")
					self.Analytics:reportBanMessageEvent("Denied")
				end
				elseif isVoiceConsentModalV1 then function()
					self.Analytics:reportInExpConsent(
						"denied",
						self.inExpUpsellEntrypoint,
						self:GetInExpUpsellAnalyticsData()
					)
					if self.inExpUpsellEntrypoint ~= VoiceChatConstants.IN_EXP_UPSELL_ENTRYPOINTS.JOIN_VOICE then
						self:showPrompt(PromptType.VoiceConsentDeclinedToast)
					end
				end
				elseif p == PromptType.DevicePermissionsModal then function()
					self.Analytics:reportDevicePermissionsModalEvent(
						"Denied",
						self:GetSessionId(),
						self:GetInExpUpsellAnalyticsData()
					)
				end
				else nil,
		}),
		CoreGui,
		"RobloxVoiceChatPromptGui"
	)
end

function VoiceChatServiceManager:showPrompt(player, errorText)
	if GetFFlagEnableVoicePromptReasonText() then
		self.errorText = errorText or nil
	end
	self:createPromptInstance(function()
		result:debug("Show Prompt: {}", player)
		self.promptSignal:fire(player)
	end, player)
end

function VoiceChatServiceManager:showJoinVoicePrompt()
	self:showPrompt(PromptType.UnifiedJoinVoiceToast)
	pcall(function()
		AppStorageService:SetItem(VoiceChatConstants.VOICE_WITH_TC_TOAST_KEY, "true")
		AppStorageService:Flush()
	end)
end

function VoiceChatServiceManager:CheckAndShowPermissionPrompt()
	local function showPrompt()
		local userEligible = self.userEligible
		if self.voiceEnabled or userEligible then
			return self.PermissionsService:hasPermissions({
				PermissionsProtocol.Permissions.MICROPHONE_ACCESS,
			}):andThen(function(p)
				if p and p.status == PermissionsProtocol.Status.DENIED then
					self:showPrompt(PromptType.Permission)
				end
			end)
		end
		return Promise.resolve()
	end
	if GetFFlagEnableUniveralVoiceToasts() then
		return showPrompt()
	end
	return self:asyncInit():andThen(function() end):catch(function()
		return showPrompt()
	end)
end

function VoiceChatServiceManager:showDataConsentToast()
	local ageVerificationOverlay = self:FetchAgeVerificationOverlay()

	local displayCheckboxInVoiceConsent = false
	if GetFFlagSeamlessVoiceConsentToastPolicy() then
		displayCheckboxInVoiceConsent = UniversalAppPolicy.getAppFeaturePolicies().getDisplayCheckboxInVoiceConsent()
			or false
	end

	local v, showDataConsentToast

	if type(ageVerificationOverlay) == "table" then
		if ageVerificationOverlay.voiceSettings then
			v = ageVerificationOverlay.voiceSettings.seamlessVoiceStatus
		else
			v = SeamlessVoiceStatus.Invalid
		end
		showDataConsentToast = ageVerificationOverlay.showDataConsentToast
	else
		showDataConsentToast = false
		v = SeamlessVoiceStatus.Invalid
	end

	if showDataConsentToast and displayCheckboxInVoiceConsent then
		if type(self:_GetShowAgeVerificationOverlay()) == "table" then
			showDataConsentToast = self:_GetShowAgeVerificationOverlay().showDataConsentToast
		else
			showDataConsentToast = false
		end
	end
	if v == SeamlessVoiceStatus.EnabledExistingUser and showDataConsentToast and displayCheckboxInVoiceConsent then
		self:RecordUserSeenModal(VoiceChatConstants.MODAL_IDS.DATA_CONSENT_TOAST)
		return self:showPrompt(PromptType.VoiceDataConsentOptOutToast)
	end
end

function VoiceChatServiceManager:CheckAndShowNotAudiblePrompt()
	if game:GetEngineFeature("VoiceChatSupported") then
		return self:asyncInit()
			:andThen(function()
				if UserSettings().GameSettings.MasterVolume == 0 then
					self:showPrompt(PromptType.NotAudible)
				end
			end)
			:catch(function() end)
	end
	return Promise.resolve()
end

function VoiceChatServiceManager:ShowNotAudiblePromptVoiceChatVolume()
	if
		not FFlagVoiceVolumeControlsEnableNotAudibleVoiceChatVolumeToast
		or not FFlagVoiceVolumeControlsEnableVoiceChatVolumeSlider
	then
		return Promise.resolve()
	end

	if game:GetEngineFeature("VoiceChatSupported") then
		return self:asyncInit()
			:andThen(function()
				if
					UserSettings().GameSettings.MasterVolume > 0
					and VoiceVolumeControlsEligibility.isVoiceChatVolumeSliderVisible(
						true,
						VoiceChatService.UseNewAudioApi
					)
					and UserSettings().GameSettings.VoiceChatVolume == 0
				then
					self:showPrompt(PromptType.NotAudibleVoiceChatVolume)
				end
			end)
			:catch(function() end)
	end
	return Promise.resolve()
end

function VoiceChatServiceManager:InitialJoinFailedPrompt()
	result:debug("JoinByGroupIdToken returns false")
	if not GetFFlagVoiceChatClientRewriteMasterLua then
		self:showPrompt(PromptType.Retry)
	end
end

function VoiceChatServiceManager:ShowVoiceToxicityFeedbackToast()
	result:debug("Sending feedback toast")
	self:showPrompt(PromptType.VoiceToxicityFeedbackToast)
end

function VoiceChatServiceManager:GetNudgeAnalyticsData()
	return Players.LocalPlayer.UserId, self:GetSessionId()
end

function VoiceChatServiceManager:GetInExpUpsellAnalyticsData()
	local playSessionId = ""
	if rbxAnalyticsServiceExposePlaySessionId then
		playSessionId = RbxAnalyticsService:GetPlaySessionId()
	end
	return game.GameId, game.PlaceId, playSessionId
end

function VoiceChatServiceManager:reportBanMessage(message: string)
	self.Analytics:reportBanMessageEventV2(
		message,
		self.banReason,
		Players.LocalPlayer.UserId,
		if self.service then self.previousSessionId else ""
	)
end

function VoiceChatServiceManager:reportJoinVoiceUpsellEvent(p: string, playSessionId: string?, p2: string?)
	local playSessionId2 = RbxAnalyticsService:GetPlaySessionId()
	if FFlagVoiceRewarmTelemetry then
		self.Analytics:reportJoinVoiceUpsellEvent(
			p,
			playSessionId2,
			self:UserVoiceEnabled(),
			playSessionId,
			p2
		)
	else
		self.Analytics:reportJoinVoiceUpsellEvent(
			p,
			playSessionId2,
			self:UserVoiceEnabled()
		)
	end
end

function VoiceChatServiceManager:reportVoiceRewarmShown()
	if self.joinVoiceButtonContext ~= "Rewarm" or self.hasReportedRewarmShown then
		return
	end
	self.hasReportedRewarmShown = true
	self.Analytics:reportVoiceRewarmShown(self:GetVoiceRewarmCookie() ~= "")
end

function VoiceChatServiceManager:SetAndSyncActive(p, active: boolean)
	self.coreVoiceManager:SetAndSyncActive(p, active)
end

function VoiceChatServiceManager:CreateAudioDeviceData(p)
	return self.coreVoiceManager:CreateAudioDeviceData(p)
end

function VoiceChatServiceManager:onInstanceAdded(player)
	return self.coreVoiceManager:onInstanceAdded(player)
end

function VoiceChatServiceManager:UpdateAudioDeviceInputDebugger()
	if fFlagDebugShowAudioDeviceInputDebugger then
		if self.voiceDebuggerInstance then
			Roact.update(
				self.voiceDebuggerInstance,
				Roact.createElement(AudioDeviceInputDebugger, {
					instances = self.audioDevices,
					mutedPlayers = self.mutedPlayers,
				})
			)
		else
			result:debug("Mounting AudioDeviceInput Debugger")
			self.voiceDebuggerInstance = Roact.mount(
				Roact.createElement(AudioDeviceInputDebugger, {
					instances = self.audioDevices,
					mutedPlayers = self.mutedPlayers,
				}),
				CoreGui,
				"RobloxVoiceChatPromptGui"
			)
		end
	end
end

function VoiceChatServiceManager:AddReverseNudgeToxicUser(
	toxicUserId: string,
	addReverseNudgeToxicUser,
	removeReverseNudgeToxicUser
)
	addReverseNudgeToxicUser(toxicUserId, "iconColorChange")

	local reverseNudgeToxicUserRemovalCallback = self.reverseNudgeToxicUserRemovalCallbacks[toxicUserId]
	if reverseNudgeToxicUserRemovalCallback ~= nil then
		task.cancel(reverseNudgeToxicUserRemovalCallback)
	end

	local thread = task.delay(GetFIntVoiceReverseNudgeUXDisplayTimeSeconds(), function()
		removeReverseNudgeToxicUser(toxicUserId)
		self.reverseNudgeToxicUserRemovalCallbacks[toxicUserId] = nil
	end)
	self.reverseNudgeToxicUserRemovalCallbacks[toxicUserId] = thread
end

function VoiceChatServiceManager:onInstanceRemove(p)
	return self.coreVoiceManager:onInstanceRemove(p)
end

function VoiceChatServiceManager:hookupAudioDeviceInputListener()
	return self.coreVoiceManager:hookupAudioDeviceInputListener()
end

function VoiceChatServiceManager:ToggleMutePlayer(p: number, p2: string)
	return self.coreVoiceManager:ToggleMutePlayer(p, p2)
end

function VoiceChatServiceManager:MuteAll(flag: boolean, p: string)
	return self.coreVoiceManager:MuteAll(flag, p)
end

function VoiceChatServiceManager:ToggleMuteSome(p, enabled: boolean, p2: string, p3: string)
	return self.coreVoiceManager:ToggleMuteSome(p, enabled, p2, p3)
end

function VoiceChatServiceManager.FireMuteNonFriendsEvent(p)
	p.mutedNonFriends:Fire()
end

function VoiceChatServiceManager:EnsureCorrectMuteState(items, mutedPlayer: boolean)
	local set = {}

	for _, item in items do
		local participant = self.participants[tostring(item)]
		if participant and participant.isMutedLocally ~= mutedPlayer then
			if VoiceChatService.UseNewAudioApi then
				set[item] = true
				self.mutedPlayers[item] = mutedPlayer
			else
				self.service:SubscribePause(item, mutedPlayer)
			end

			participant.isMutedLocally = mutedPlayer
			self.participantsUpdate:Fire(self.participants)
		end
	end

	if VoiceChatService.UseNewAudioApi then
		for k in self.audioDevices do
			if k.Player and set[k.Player.UserId] then
				if enableMutedByLocalUser and k.Player ~= Players.LocalPlayer then
					k.MutedByLocalUser = mutedPlayer
				else
					k.Active = not mutedPlayer
				end
			end
		end
	end
end

function VoiceChatServiceManager.FireUserAgencySelectedEvent(p, flag: boolean)
	p.userAgencySelected:Fire(flag)
end

function VoiceChatServiceManager:ParticipantStateToIcon(data, p)
	local v = VOICE_STATE.INACTIVE
	if not data.subscriptionCompleted then
		v = VOICE_STATE.CONNECTING
	elseif data.isMutedLocally then
		v = VOICE_STATE.LOCAL_MUTED
	elseif data.isMuted then
		v = VOICE_STATE.MUTED
	elseif data.isSignalActive then
		v = VOICE_STATE.TALKING
	end

	return getIcon(v, p)
end

function VoiceChatServiceManager:VoiceStateToIcon(p, p2, p3)
	return getIcon(p, p2, p3)
end

function VoiceChatServiceManager:GetIcon(p, p2)
	return getIconSrc(p, p2)
end

function VoiceChatServiceManager:JoinVoice(object)
	local joinVoiceButtonContext
	local text
	if FFlagVoiceRewarmTelemetry then
		joinVoiceButtonContext = self.joinVoiceButtonContext
		self.joinVoiceButtonContext = nil
	end

	local v
	if FFlagVoiceRewarmGrafanaMetrics and joinVoiceButtonContext == "Rewarm" then
		v = self:GetVoiceRewarmCookie() ~= ""
	end
	if defineFastFlag10 and not defineFastFlag11 then
		result:debug("Consuming voice re-warm cookie on JoinVoice")
		self:SetVoiceRewarmCookie("true")
	end
	local ageVerificationOverlay = self:FetchAgeVerificationOverlay()

	local showVoiceInExperienceUpsellVariant
	if defineFastFlag13 then
		showVoiceInExperienceUpsellVariant = if type(ageVerificationOverlay) == "table"
			then ageVerificationOverlay.showVoiceInExperienceUpsellVariant
			else nil
	else
		showVoiceInExperienceUpsellVariant = ageVerificationOverlay.showVoiceInExperienceUpsellVariant
	end

	local v2 = showVoiceInExperienceUpsellVariant or VoiceChatConstants.IN_EXP_UPSELL_VARIANT.VARIANT3
	if not FFlagVoiceRewarmTelemetry then
		self.Analytics:reportJoinVoiceButtonEvent("clicked", self:GetInExpUpsellAnalyticsData())
	end

	if self.previousGroupId then
		if FFlagVoiceRewarmTelemetry then
			text = "RejoinPreviousChannel"
		end

		self:RejoinPreviousChannel()
		self:showJoinVoicePrompt()
		self:ShowVoiceUI()
		self:SetVoiceConnectCookieValue(true)
	elseif GetFFlagNonVoiceFTUX() and self.isShowingFTUX then
		if FFlagVoiceRewarmTelemetry then
			text = "ExitFtux"
		end

		self:HideFTUX(AppStorageService)
	elseif self.deniedMicPermissions then
		if FFlagVoiceRewarmTelemetry then
			text = "MicPermissionPrompt"
		end
		self:CheckAndShowPermissionPrompt()
	elseif self:UserVoiceEnabled() then
		if FFlagVoiceRewarmTelemetry then
			text = "FirstJoinSession"
		end
		self.isInitialJoin = true
		self.attemptVoiceRejoin:Fire()
		if self:IsNewSeamlessVoiceUserDisconnect() then
			self:SetVoiceConnectCookieValue(true)
			self:SetNewUserFTUXCookieValue(true)
		end
	elseif defineFastFlag8 and self:UserOnlyEligibleForVoiceViaOverlay() or self:UserOnlyEligibleForVoice() then
		if FFlagVoiceRewarmTelemetry then
			text = "ConsentModal"
		end

		if GetFFlagDisableConsentModalForExistingUsers() and self:IsSeamlessVoice() then
			self:EnableVoice()
		else
			self:SetInExpUpsellEntrypoint(VoiceChatConstants.IN_EXP_UPSELL_ENTRYPOINTS.JOIN_VOICE)

			local inExpUpsellPrompt = self:GetInExpUpsellPromptFromEnum(v2)
			self:showPrompt(inExpUpsellPrompt)
		end
	elseif self:EligibleForAgeCheckToast() then
		if FFlagVoiceRewarmTelemetry then
			text = "AgeCheckToast"
		end
		self:showPrompt(PromptType.AgeCheckForVoiceToast)
	elseif
		GetFFlagIntegratePhoneUpsellJoinVoice()
		and GetFFlagEnableInExpPhoneVoiceUpsellEntrypoints()
		and not self:UserVoiceEnabled()
		and self:FetchPhoneVerificationUpsell(VoiceChatConstants.IN_EXP_PHONE_UPSELL_IXP_LAYER) == VoiceChatConstants.PHONE_UPSELL_VALUE_PROP.VoiceChat
	then
		if FFlagVoiceRewarmTelemetry then
			text = "PhoneUpsell"
		end

		if object then
			object:SetVisibility(false, true)
		end
		self:ShowInExperiencePhoneVoiceUpsell(
			VoiceChatConstants.IN_EXP_UPSELL_ENTRYPOINTS.JOIN_VOICE,
			VoiceChatConstants.IN_EXP_PHONE_UPSELL_IXP_LAYER
		)
	elseif self:EligibleForFaeUpsell() then
		if FFlagVoiceRewarmTelemetry then
			text = "FaeUpsell"
		end
		if self.pendingConnectionSource == nil then
			self.pendingConnectionSource = VoiceChatConstants.VOICE_CONNECTION_SOURCE.IN_EXPERIENCE
		end
		self.coreVoiceManager:OptUserToJoinVoice()
		local overlayStore = getOverlayStore(false)
		if not FFlagVoiceRewarmTelemetry then
			self:reportJoinVoiceUpsellEvent("Click")
		end
		overlayStore.setCurrentOverlay(OverlayTypes.SocialUpsell, {
			upsellType = SocialUpsellType.FacialAgeEstimation,
			data = {
				isInExperience = true,
				countDownBadgeText = nil,
				isPhase2 = true,

				upsellEntrySurface = enum.UpsellEntrySurfaceType.InExperienceVoiceChatIcon,
				upsellEntryComponent = enum.UpsellComponent.Modal,
				upsellPurpose = enum.UpsellStage.Fae,
			},
		})
	end

	if FFlagVoiceRewarmTelemetry then
		local inExpUpsellAnalyticsData, placeId, playSessionId = self:GetInExpUpsellAnalyticsData()
		self.Analytics:reportJoinVoiceButtonEvent(
			"clicked", inExpUpsellAnalyticsData, placeId, playSessionId, joinVoiceButtonContext, text
		)
		self:reportJoinVoiceUpsellEvent("Click", joinVoiceButtonContext, text)
	end

	if FFlagVoiceRewarmGrafanaMetrics and v ~= nil then
		self.Analytics:reportVoiceRewarmClicked(v, text)
	end

	if self:IsSeamlessVoice() then
		task.spawn(function()
			self.coreVoiceManager:PostUserVoiceConnectionStatus(true)
		end)
	end
end

function VoiceChatServiceManager:_applyJoinIntentWithoutVoice()
	if self:ShouldShowJoinVoice() then
		return
	end

	self.coreVoiceManager.hasOptedToJoinVoiceOnAgeVerification = false
	self.ageCheckEndedWithoutVoice:Fire()
	local micManager = self:GetMicManager()
	if micManager and micManager:GetConsumerCount() > 0 then
		micManager:SetMicActiveForAllConsumers(true, "AgeCheckJoinIntent")
	end
end

function VoiceChatServiceManager:EligibleForFaeUpsell()
	return self.coreVoiceManager:EligibleForFaeUpsell()
		and self.AvatarChatService:deviceMeetsRequirementsForFeature(Enum.DeviceFeatureType.InExperienceFAE)
		and (not FFlagTestDeviceForFAEUpsell or deviceMeetsRequirementsForFAE())
end

function VoiceChatServiceManager:EligibleForAgeCheckToast()
	return self.coreVoiceManager:EligibleForAgeCheckToast()
end

function VoiceChatServiceManager:ShouldShowJoinVoice()
	if FFlagVoiceRewarmTelemetry then
		if self:EligibleForFaeUpsell() then
			self.joinVoiceButtonContext = "FaeUpsell"
			return true
		end

		if
			self:HasSeamlessVoiceFeature(VoiceChatCore.Constants.SeamlessVoiceFeatures.InitialJoinVoice)
			and self:GetVoiceConnectCookie() == ""
		then
			self.joinVoiceButtonContext = "VoiceFtux"
			return true
		end

		if
			defineFastFlag10
			and (if defineFastFlag11 then self:ShouldRewarmUser() else self:GetVoiceRewarmCookie() == "")
			and self:GetVoiceConnectCookie() == "false"
			and self:UserVoiceEnabled()
		then
			self.joinVoiceButtonContext = "Rewarm"
			return true
		end
	elseif
		self:EligibleForFaeUpsell()
		or self:HasSeamlessVoiceFeature(VoiceChatCore.Constants.SeamlessVoiceFeatures.InitialJoinVoice)
			and self:GetVoiceConnectCookie() == ""
		or defineFastFlag10
			and (if defineFastFlag11 then self:ShouldRewarmUser() else self:GetVoiceRewarmCookie() == "")
			and self:VoiceChatEnded()
	then
		return true
	end

	if self:EligibleForAgeCheckToast() then
		if defineFastFlag14 then
			self.joinVoiceButtonContext = "AgeCheckToast"
		end
		return true
	end

	local userInInExperienceUpsellTreatment = self:UserInInExperienceUpsellTreatment()
	local userOnlyEligibleForVoice = self:UserOnlyEligibleForVoice() or self:UserVoiceEnabled()

	if
		GetFFlagIntegratePhoneUpsellJoinVoice()
		and GetFFlagEnableInExpPhoneVoiceUpsellEntrypoints()
		and not userOnlyEligibleForVoice
		and not self:UserVoiceEnabled()
		and self:FetchPhoneVerificationUpsell(VoiceChatConstants.IN_EXP_PHONE_UPSELL_IXP_LAYER) == VoiceChatConstants.PHONE_UPSELL_VALUE_PROP.VoiceChat
	then
		if defineFastFlag14 then
			self.joinVoiceButtonContext = "PhoneUpsell"
		end
		return true
	end

	if defineFastFlag14 and userInInExperienceUpsellTreatment and userOnlyEligibleForVoice then
		self.joinVoiceButtonContext = "InExpUpsell"
	end

	return userInInExperienceUpsellTreatment and userOnlyEligibleForVoice
end

function VoiceChatServiceManager:ShouldShowJoinVoiceOnDisconnect()
	return self.coreVoiceManager:ShouldShowJoinVoiceOnDisconnect()
end

function VoiceChatServiceManager:IsSeamlessVoice()
	if GetFFlagCheckUniversePlaceBeforeSuspending() then
		return self.coreVoiceManager:IsSeamlessVoice()
	end
	local ageVerificationOverlay = self:FetchAgeVerificationOverlay()
	if not ageVerificationOverlay or not ageVerificationOverlay.voiceSettings then
		result:error("VoiceChatServiceManager:IsSeamlessVoice() - ageVerificationOverlayData or voiceSettings is nil")
		return false
	end

	local seamlessVoiceStatus = ageVerificationOverlay.voiceSettings.seamlessVoiceStatus
	return seamlessVoiceStatus == SeamlessVoiceStatus.EnabledExistingUser
		or seamlessVoiceStatus == SeamlessVoiceStatus.EnabledNewUser
end

function VoiceChatServiceManager:HasSeamlessVoiceFeature(initialJoinVoice)
	return self.coreVoiceManager:HasSeamlessVoiceFeature(initialJoinVoice)
end

function VoiceChatServiceManager:IsNewSeamlessVoiceUserDisconnect()
	return self.coreVoiceManager:IsNewSeamlessVoiceUserDisconnect()
end

function VoiceChatServiceManager:GetConnectDisconnectButtonAnalyticsData(flag: boolean)
	local playSessionId = ""
	if rbxAnalyticsServiceExposePlaySessionId then
		playSessionId = RbxAnalyticsService:GetPlaySessionId()
	end
	local sessionIds = { game.GameId, game.PlaceId, playSessionId }
	if flag and self:getService() then
		table.insert(sessionIds, self:GetSessionId())
	end
	return unpack(sessionIds)
end

function VoiceChatServiceManager:GetConnectDisconnectAnalyticsData()
	local connectDisconnectAnalyticsData = {}
	local playSessionId = ""
	if rbxAnalyticsServiceExposePlaySessionId then
		playSessionId = RbxAnalyticsService:GetPlaySessionId()
	end

	connectDisconnectAnalyticsData.universeId = game.GameId
	connectDisconnectAnalyticsData.placeId = game.PlaceId
	connectDisconnectAnalyticsData.playSessionId = playSessionId
	if GetFFlagNonVoiceFTUX() then
		connectDisconnectAnalyticsData.voiceSessionId = if self.service then self:GetSessionId() else ""
	else
		connectDisconnectAnalyticsData.voiceSessionId = self:GetSessionId()
	end
	connectDisconnectAnalyticsData.durationTimestamp = default:getTimestamp()

	return connectDisconnectAnalyticsData
end

function VoiceChatServiceManager:Leave()
	self:ensureInitialized("leave")
	self:SetVoiceConnectCookieValue(false)
	self.Analytics:reportConnectDisconnectEvents("voiceDisconnectEvent", self:GetConnectDisconnectAnalyticsData())
	local groupId = self.service:GetGroupId()
	local previousMutedState = self.service:IsPublishPaused()
	if GetFFlagVoiceChatClientRewriteMasterLua() then
		local VoiceChatService = game:GetService("VoiceChatService")
		if VoiceChatService then
			VoiceChatService:leaveVoice()
		end
	else
		self.service:Leave()
	end
	self:HideVoiceUI()
	self.previousGroupId = groupId
	self.previousMutedState = previousMutedState
	if self:IsSeamlessVoice() then
		task.spawn(function()
			self.coreVoiceManager:PostUserVoiceConnectionStatus(false)
		end)
	end
end

function VoiceChatServiceManager:GetVoiceToggleDisplayState(p): string?
	local voiceChatState = Enum.VoiceChatState
	local v = if p ~= nil then p elseif self.service then self.service.VoiceChatState else nil

	if v == voiceChatState.Joined then
		return "Connected"
	elseif v == nil or v == voiceChatState.Ended or v == voiceChatState.Failed or v == voiceChatState.Idle then
		return "Disconnected"
	end
	return nil
end

function VoiceChatServiceManager:UserToggleVoice(flag: boolean)
	local voiceChatState = Enum.VoiceChatState
	local voiceChatState2 = if self.service then self.service.VoiceChatState else nil
	if flag then
		if
			voiceChatState2 == voiceChatState.Joined
			or voiceChatState2 == voiceChatState.Joining
			or voiceChatState2 == voiceChatState.JoiningRetry
		then
			return
		end
	elseif voiceChatState2 == nil or self:VoiceChatEnded() or voiceChatState2 == voiceChatState.Failed then
		return
	end

	if FFlagVoiceRewarmTelemetry then
		local connectDisconnectButtonAnalyticsData, v, v2, v3 = self:GetConnectDisconnectButtonAnalyticsData(flag)
		self.Analytics:reportJoinVoiceButtonEventWithVoiceSessionId(
			"clicked",
			connectDisconnectButtonAnalyticsData,
			v,
			v2,
			v3,
			self.joinVoiceButtonContext
		)
	else
		self.Analytics:reportJoinVoiceButtonEventWithVoiceSessionId(
			"clicked",
			self:GetConnectDisconnectButtonAnalyticsData(flag)
		)
	end

	if flag then
		self.pendingConnectionSource = VoiceChatConstants.VOICE_CONNECTION_SOURCE.SETTINGS_TOGGLE_ON
		self:JoinVoice()
	else
		self.pendingDisconnectReason = VoiceChatConstants.VOICE_DISCONNECT_REASON.USER_DISCONNECT
		self:Leave()
	end
end

function VoiceChatServiceManager:GetVoiceStateFromEnum(key)
	if not v[key] then
		v = {
			[Enum.VoiceChatState.Idle] = VOICE_STATE.HIDDEN,
			[Enum.VoiceChatState.Joining] = VOICE_STATE.CONNECTING,
			[Enum.VoiceChatState.JoiningRetry] = VOICE_STATE.CONNECTING,
			[Enum.VoiceChatState.Joined] = VOICE_STATE.MUTED,
			[Enum.VoiceChatState.Leaving] = VOICE_STATE.MUTED,
			[Enum.VoiceChatState.Ended] = VOICE_STATE.HIDDEN,
			[Enum.VoiceChatState.Failed] = VOICE_STATE.ERROR,
		}
	end
	return v[key]
end

function VoiceChatServiceManager:GetInExpUpsellPromptFromEnum(key: string)
	return voiceConsentModalVs[key]
end

function VoiceChatServiceManager:getRecentUsersInteractionData()
	return self.coreVoiceManager:getRecentUsersInteractionData()
end

function VoiceChatServiceManager:_setRecentUserState(p, userId)
	return self.coreVoiceManager:_setRecentUserState(p, userId)
end

function VoiceChatServiceManager:_updateRecentUsersInteractionData()
	return self.coreVoiceManager:_updateRecentUsersInteractionData()
end

function VoiceChatServiceManager:SetupParticipantListeners()
	return self.coreVoiceManager:SetupParticipantListeners()
end

function VoiceChatServiceManager:Disconnect()
	if FFlagProactiveVoiceRestrictionsUFR then
		self.voiceRestrictionController.dispose()
	end
	if FFlagProactiveVoiceRestrictionsUFR and FFlagReactiveVoiceRestrictionsUFR then
		self.voiceInterventionConnection:disconnect()
	end
	self.coreVoiceManager:Disconnect()
	self.coreVoiceManager:unsubscribeAll()
end

function VoiceChatServiceManager:GetSendMuteEvent()
	return self.coreVoiceManager:GetSendMuteEvent()
end

function VoiceChatServiceManager:ToggleMic(p: string?)
	return self.coreVoiceManager:ToggleMic(p)
end

function VoiceChatServiceManager:SubscribeRetry(p: number)
	self:ensureInitialized("subscribe retry")
	result:debug("Attempting to retry connection to user: {}", shorten(p)) -- inferred equivalent call
	self.service:SubscribeRetry(p)
end

function VoiceChatServiceManager:JoinByGroupIdToken(previousGroupId, previousMutedState)
	return self.coreVoiceManager:JoinByGroupIdToken(previousGroupId, previousMutedState)
end

function VoiceChatServiceManager:RejoinPreviousChannel()
	local previousGroupId = self.previousGroupId
	local previousMutedState = self.previousMutedState
	result:debug("Rejoining previous channel {} with mute status {}", previousGroupId, previousMutedState)

	pcall(function()
		if GetFFlagVoiceChatClientRewriteMasterLua() then
			self.coreVoiceManager:RejoinVoice()
			local connectDisconnectAnalyticsData = self:GetConnectDisconnectAnalyticsData()
			connectDisconnectAnalyticsData.connectionSource = self.pendingConnectionSource
			self.pendingConnectionSource = nil
			self.Analytics:reportConnectDisconnectEvents("voiceConnectEvent", connectDisconnectAnalyticsData)
			if defineFastFlag12 then
				self.Analytics:reportVoiceConnected(
					getEnumName( -- inferred equivalent call
						VoiceChatConstants.VOICE_CONNECTION_SOURCE,
						connectDisconnectAnalyticsData.connectionSource
					)
				)
			end
			self.voiceConnectEventReportedForActiveSession = true
		elseif previousGroupId and previousGroupId ~= "" then
			self.service:Leave()
			local joined = self.service:JoinByGroupIdToken(previousGroupId, previousMutedState, true)
			if joined then
				local connectDisconnectAnalyticsData = self:GetConnectDisconnectAnalyticsData()
				connectDisconnectAnalyticsData.connectionSource = self.pendingConnectionSource
				self.pendingConnectionSource = nil
				self.Analytics:reportConnectDisconnectEvents("voiceConnectEvent", connectDisconnectAnalyticsData)
				if defineFastFlag12 then
					self.Analytics:reportVoiceConnected(
						getEnumName( -- inferred equivalent call
							VoiceChatConstants.VOICE_CONNECTION_SOURCE,
							connectDisconnectAnalyticsData.connectionSource
						)
					)
				end
				self.voiceConnectEventReportedForActiveSession = true
			else
				self:InitialJoinFailedPrompt()
			end
		end
	end)
end

function VoiceChatServiceManager:SwitchDevice(p, p2, p3)
	if p == VOICE_CHAT_DEVICE_TYPE.Input then
		SoundService:SetInputDevice(p2, p3)
		result:info("[InputDeviceSelection] Setting SS Mic Device To {} {}", p2, p3)
	else
		SoundService:SetOutputDevice(p2, p3)
		result:info("[OutputDeviceSelection] Setting SS Speaker Device To {} {}", p2, p3)
	end
end

function VoiceChatServiceManager:GetDevices(p)
	local success, result, v, v2 = pcall(function()
		if p == VOICE_CHAT_DEVICE_TYPE.Input then
			return SoundService:GetInputDevices()
		end
		return SoundService:GetOutputDevices()
	end)

	return success, result, v, v2
end

function VoiceChatServiceManager:VoiceChatAvailable(): boolean
	local service = self.service
	if self.available == nil and service then
		self.version = service:GetVoiceChatApiVersion()
		if self.version >= MIN_VOICE_CHAT_API_VERSION then
			self.available = service:GetVoiceChatAvailable()
			while self.available == VOICE_CHAT_AVAILABILITY.Checking do
				wait(1)
				self.available = service:GetVoiceChatAvailable()
			end
		end
	end

	if not service then return false end
	return self.version >= MIN_VOICE_CHAT_API_VERSION and self.available == VOICE_CHAT_AVAILABILITY.Available
end

function VoiceChatServiceManager:VoiceChatEnded(): boolean
	if self.service then
		local voiceChatState = self.service.VoiceChatState
		if defineFastFlag6 then
			return voiceChatState == Enum.VoiceChatState.Ended
		end
		return voiceChatState == Enum.VoiceChatState.Ended or voiceChatState == Enum.VoiceChatState.Idle
	end

	return true
end

function VoiceChatServiceManager:UnmountPrompt()
	if self.voiceChatPromptInstance ~= nil then
		Roact.unmount(self.voiceChatPromptInstance)
		self.voiceChatPromptInstance = nil
	end
end

VoiceChatServiceManager.default = VoiceChatServiceManager.new(
	CoreVoiceManager.default,
	nil,
	HttpRbxApiService,
	PermissionsProtocol.default,
	BlockingUtility:GetAfterBlockedStatusChangedEvent()
)

return VoiceChatServiceManager