local RunService = game:GetService("RunService")

local parent = script.Parent
local parent2 = parent.Parent

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local SoundService = game:GetService("SoundService")
local VoiceChatService = game:GetService("VoiceChatService")
local HttpService = game:GetService("HttpService")
local FFlagUseAudioDeviceInputAddedSignal = require(parent2.SharedFlags).FFlagUseAudioDeviceInputAddedSignal
local HttpRbxApiService = game:GetService("HttpRbxApiService")
local AppStorageService = game:GetService("AppStorageService")
local NotificationService = game:GetService("NotificationService")
local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local IXPServiceWrapper = require(parent2.IXPServiceWrapper).IXPServiceWrapper
local Players2 = game:GetService("Players")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local ThirdPartyUserService = game:GetService("ThirdPartyUserService")
local AdService = game:GetService("AdService")
local Chat = game:GetService("Chat")

local Constants = require(script.Parent.Constants)
local Utils = require(script.Parent.Utils)
local Flags = script.Parent.Flags
local Analytics = require(script.Parent.Analytics)
local Requests = script.Parent.Requests

local Promise = require(parent2.Promise)
local Cryo = require(parent2.Cryo)
local default = require(parent2.CallProtocol).CallProtocol.default
local Enums = require(parent2.CallProtocol).Enums
local PermissionsProtocol = require(parent2.PermissionsProtocol).PermissionsProtocol
local BlockingUtility = require(parent2.BlockingUtility)

local CoreGui = game:GetService("CoreGui")

local log = require(parent2.CoreScriptsInitializer).CoreLogger:new(script.Name)

local defineFastFlag = game:DefineFastFlag("StringKeyFixForParticipantsTable", false)
local defineFastFlag2 = game:DefineFastFlag("ConsoleVoiceIXPEnabled", false)
local FFlagExpChatDictation = require(parent2.SharedFlags).FFlagExpChatDictation
local FFlagMicIndicatorRequiresVoiceDevice = require(parent2.SharedFlags).FFlagMicIndicatorRequiresVoiceDevice
local FFlagFindVoiceChatDeviceByTag = require(Flags.FFlagFindVoiceChatDeviceByTag)
local FFlagFaeEnablesVoiceDevice = require(parent2.SharedFlags).FFlagFaeEnablesVoiceDevice
local FFlagAgeCheckJoinIntentUnmutes = require(parent2.SharedFlags).FFlagAgeCheckJoinIntentUnmutes
local FFlagHideMicWhileJoinVoiceShown = require(parent2.SharedFlags).FFlagHideMicWhileJoinVoiceShown

local defineFastString = game:DefineFastString("ConsoleVoiceIXPLayerName", "User.Communication.ConsoleVoice")

local defineFastString2 = game:DefineFastString("ConsoleVoiceEnabledIXPLayerValue", "ConsoleVoiceEnabled")

local defineFastFlag3 = game:DefineFastFlag("SendVoiceCapturedDuringVideoCaptureEvent", false)

game:DefineFastInt("VoiceRewarmReArmCount", 0)

local function findLocalVoiceChatAudioDeviceInput(localPlayer) -- 3 equivalent calls inferred from this helper
	if Utils.canFindVoiceChatAudioDeviceInputByTag(VoiceChatService) then
		return Utils.findVoiceChatAudioDeviceInput(localPlayer)
	end
	return localPlayer:FindFirstChildOfClass("AudioDeviceInput")
end

local function isLocalVoiceChatAudioDeviceInput(input) -- 2 equivalent calls inferred from this helper
	if input.Player ~= Players.LocalPlayer then
		return false
	end
	return not Utils.canFindVoiceChatAudioDeviceInputByTag(VoiceChatService) or Utils.isVoiceChatAudioDeviceInput(input)
end

local GetFFlagFixSeamlessVoiceIntegrationWithPrivateVoice = require(parent2.SharedFlags).GetFFlagFixSeamlessVoiceIntegrationWithPrivateVoice
local GetFFlagLuaConsumePlayerModerated = require(Flags.GetFFlagLuaConsumePlayerModerated)
local GetFFlagLocalMutedNilFix = require(parent2.SharedFlags).GetFFlagLocalMutedNilFix
local GetFFlagEnableVoiceReverseNudge = require(Flags.GetFFlagEnableVoiceReverseNudge)
local GetFFlagClearUserFromRecentVoiceDataOnLeave = require(Flags.GetFFlagClearUserFromRecentVoiceDataOnLeave)
local GetFIntVoiceUsersInteractionExpiryTimeSeconds = require(Flags.GetFIntVoiceUsersInteractionExpiryTimeSeconds)
local GetFFlagAvatarChatServiceEnabled = require(parent2.SharedFlags).GetFFlagAvatarChatServiceEnabled
local GetFFlagVoiceChatServiceManagerUseAvatarChat = require(Flags.GetFFlagVoiceChatServiceManagerUseAvatarChat)
local GetFFlagJoinWithoutMicPermissions = require(parent2.SharedFlags).GetFFlagJoinWithoutMicPermissions
local GetFFlagBatchVoiceParticipantsUpdates = require(Flags.GetFFlagBatchVoiceParticipantsUpdates)
local GetFIntThrottleParticipantsUpdateMs = require(Flags.GetFIntThrottleParticipantsUpdateMs)
local GetFFlagSeamlessVoiceFTUX = require(parent2.SharedFlags).GetFFlagSeamlessVoiceFTUX
local GetFFlagEnableFtuxExitOnMuteToggle = require(Flags.GetFFlagEnableFtuxExitOnMuteToggle)
local GetFFlagEnableSeamlessVoiceFeature = require(Flags.GetFFlagEnableSeamlessVoiceFeature)
local GetFFlagFixGetPlayerByUserIdStringCast = require(Flags.GetFFlagFixGetPlayerByUserIdStringCast)
local fFlagDebugShowAudioDeviceInputDebugger = require(parent2.SharedFlags).GetFFlagDebugShowAudioDeviceInputDebugger()

local defineFastString3 = game:DefineFastString("VoicePerformanceThrottlingIXPLayerName", "Voice.Performance")

local defineFastString4 = game:DefineFastString("ThrottleParticipantsUpdateIXPLayerValue", "ThrottleParticipantsUpdate")
local fFlagUseAudioAnalyzer = require(Flags.GetFFlagUseAudioAnalyzerForLocalMetering2)()
local defineFastFlag4 = game:DefineFastFlag("StopModerationConnectionOnLeave", false)

local voiceVolumeControlsApplyGameSettingsVoiceVolume = game:GetEngineFeature("VoiceVolumeControlsApplyGameSettingsVoiceVolume")

local defineFastFlag5 = game:DefineFastFlag("VoiceVolumeControlsEnableVoiceVolumeEligibilityTelemetry", false)

local fFlagVoiceVolumeControlsEnableVoiceVolumeImpressionsTelemetry = require(Flags.GetFFlagVoiceVolumeControlsEnableVoiceVolumeImpressionsTelemetry)()
local VoiceVolumeControlsEligibility = require(parent.VoiceVolumeControlsEligibility)

local enableMutedByLocalUser = game:GetEngineFeature("EnableMutedByLocalUser")
local defineFastFlag6 = game:DefineFastFlag("VoiceChatMuteAllSyncMutedPlayers", false)

local rbxAnalyticsServiceExposePlaySessionId = game:GetEngineFeature("RbxAnalyticsServiceExposePlaySessionId")

local GetFFlagEnableVoiceChatMuteForVideoCaptures = require(parent2.SharedFlags).GetFFlagEnableVoiceChatMuteForVideoCaptures

local fFlagEnableVoiceChatMute = defineFastFlag3 and GetFFlagEnableVoiceChatMuteForVideoCaptures()
local GetFFlagDebugVoiceChatMicPermissionCliBypass = require(Flags.GetFFlagDebugVoiceChatMicPermissionCliBypass)

local GetFFlagEnableVoiceSignal = require(parent2.SharedFlags).GetFFlagEnableVoiceSignal

local GetFFlagEnableInExpPhoneVoiceUpsellEntrypoints = require(parent2.SharedFlags).GetFFlagEnableInExpPhoneVoiceUpsellEntrypoints
local GetFFlagVoiceChatClientRewriteMasterLua = require(parent2.SharedFlags).GetFFlagVoiceChatClientRewriteMasterLua

local GetFFlagCheckUniversePlaceBeforeSuspending = require(parent2.SharedFlags).GetFFlagCheckUniversePlaceBeforeSuspending
local FFlagEnablePartyVoiceChangersInLua = require(parent2.SharedFlags).FFlagEnablePartyVoiceChangersInLua
local FFlagReactiveVoiceRestrictionsUFR = require(parent2.SharedFlags).FFlagReactiveVoiceRestrictionsUFR
local FFlagSkipVoiceInTeamCreateViewer = require(Flags.FFlagSkipVoiceInTeamCreateViewer)
local GetFFlagCoreMicManagerRefactor = require(Flags.GetFFlagCoreMicManagerRefactor)
local GetFFlagMicConsumerRegistry = require(Flags.GetFFlagMicConsumerRegistry)
local FFlagMicSyncVoiceDeviceAcrossRejoin = require(Flags.FFlagMicSyncVoiceDeviceAcrossRejoin)
local FFlagVoiceDeferJoinWhileAdPlaying = require(Flags.FFlagVoiceDeferJoinWhileAdPlaying)
local MicInputManager = if GetFFlagCoreMicManagerRefactor() then require(script.Parent.MicInputManager) else nil

local WATCHED_NAMESPACES = Constants.WATCHED_NAMESPACES
local WATCHED_MESSAGE_TYPES = Constants.WATCHED_MESSAGE_TYPES
local VOICE_CHAT_AVAILABILITY = Constants.VOICE_CHAT_AVAILABILITY
local MIN_VOICE_CHAT_API_VERSION_IS_CONTEXT_ENABLED = Constants.MIN_VOICE_CHAT_API_VERSION_IS_CONTEXT_ENABLED
local MIN_VOICE_CHAT_API_VERSION_LOCAL_MIC_ACTIVITY = Constants.MIN_VOICE_CHAT_API_VERSION_LOCAL_MIC_ACTIVITY
local PERMISSION_STATE = Constants.PERMISSION_STATE
local VOICE_JOIN_PROGRESS = Constants.VOICE_JOIN_PROGRESS
local FAE_ENABLED = Constants.FAE_ENABLED
local FAE_SETTINGS_TOAST = Constants.FAE_SETTINGS_TOAST

local GetShowAgeVerificationOverlay = require(Requests.GetShowAgeVerificationOverlay)
local GetShowPhoneVerificationUpsell = require(Requests.GetShowPhoneVerificationUpsell)

local v = {
	eventName = "VoiceCapturedDuringVideoCapture",
	backends = { "EventIngest" },
	throttlingPercentage = game:DefineFastInt("VoiceCapturedDuringVideoCaptureThrottlingPercentage", 10000),
	lastUpdated = { 26, 1, 28 },
	description = "Event fired when a video capture has stopped logging if voice was captured",
	links = "",
}

local AvatarChatService = if GetFFlagAvatarChatServiceEnabled() then game:GetService("AvatarChatService") else nil
local CaptureService = if GetFFlagEnableVoiceChatMuteForVideoCaptures() then game:GetService("CaptureService") else nil
local TelemetryService = if fFlagEnableVoiceChatMute then game:GetService("TelemetryService") else nil

local CoreVoiceManager = {
	available = nil,
	canUseServicePromise = nil,
	userEligible = false,
	participants = nil,
	localMuted = nil,
	isVoiceChangerActive = false,
	isVoiceChangerHearMyselfActive = false,
	currentVoicePack = nil,
	isTalking = false,
	previousGroupId = nil,
	muteAll = false,
	previousMutedState = nil,
	permissionPromise = nil,
	hasOptedToJoinVoiceOnAgeVerification = false,
	_ageCheckJoinIntentPending = false,
	permissionState = if GetFFlagJoinWithoutMicPermissions() then PERMISSION_STATE.IDLE else nil,
	recentUsersInteractionData = nil,
	NotificationService = NotificationService,
	PermissionsService = PermissionsProtocol.default,
	ChatService = Chat,
	voiceEnabled = false,
	service = nil,
	SignalREventTable = {},
	isInCall = false,
	callMutedState = false,
	audioDeviceInputAdded = nil,
	muteChanged = Instance.new("BindableEvent"),
	voiceChangerChanged = Instance.new("BindableEvent"),
	voiceChangerHearMyselfChanged = Instance.new("BindableEvent"),
	muteAllChanged = Instance.new("BindableEvent"),
	participantLeft = Instance.new("BindableEvent"),
	participantJoined = Instance.new("BindableEvent"),
	participantsUpdate = Instance.new("BindableEvent"),
	talkingChanged = Instance.new("BindableEvent"),
	attemptVoiceRejoin = Instance.new("BindableEvent"),
	onPlayerMuteToggled = Instance.new("BindableEvent"),
	setVoiceUIVisibility = Instance.new("BindableEvent"),
	communicationPermissionsResult = nil,
	VoiceJoinProgress = VOICE_JOIN_PROGRESS.Idle,
	VoiceJoinProgressChanged = Instance.new("BindableEvent"),
	_voiceVolumeEligibilityReported = false,
	mutedPlayers = {},
	voiceChangerActivePlayers = {},
	BlockStatusChanged = nil,
	AvatarChatService = AvatarChatService,
	HttpRbxApiService = HttpRbxApiService,
	ThirdPartyUserService = ThirdPartyUserService,
	CaptureService = CaptureService,
	TelemetryService = TelemetryService,
	SendMuteEvent = nil,
	SetVoicePackEvent = nil,
	VoiceChangerWasToggledEvent = nil,
	InputToModifierWire = nil,
	PartyVoiceDeviceInput = nil,
	_mutedAnyone = false,
	canUseServiceResult = nil,
	signalRConnectionChanged = nil,
	signalRConnection = nil,
	AdService = AdService,
	isPlayerWatchingAd = false,
	options = {
		allowSeamlessVoice = true,
		passInitErrorInPromiseReject = false,
		forceVoiceEnabled = false,
	},
	initializedPostSuspension = false,
	voiceCapturedDuringVideoCapture = false,
	_voiceJoinTimestampMs = nil,
	_voiceVolumeSliderEligibleAtJoin = false,
	_gameSettingsOpenedTimestampMs = nil,
	_userAudioEnabledConnection = nil,
	_voiceConsumerAwaitingDevice = false,
	_voiceConsumerDevice = nil,
}

local set = { localMuted = true, isTalking = true, permissionState = true }

function CoreVoiceManager:__index(key)
	if GetFFlagCoreMicManagerRefactor() then
		local result = rawget(self, "micManager")
		if result and set[key] then
			return result[key]
		end
	end
	return CoreVoiceManager[key]
end

function CoreVoiceManager:__newindex(key, value)
	if GetFFlagCoreMicManagerRefactor() then
		local result = rawget(self, "micManager")
		if result and set[key] then
			result[key] = value
			return
		end
	end
	rawset(self, key, value)
end

function CoreVoiceManager.new(
	blockStatusChanged,
	permissionsService,
	httpRbxApiService,
	service,
	p,
	notificationService,
	avatarChatService,
	appStorageService,
	thirdPartyUserService,
	captureService,
	adService
)
	local self = setmetatable({
		previousSessionId = nil,
		HttpRbxApiService = httpRbxApiService,
		eventEmitter = Utils.EventEmitter.new(),
		service = service,
		PermissionsService = permissionsService,
		NotificationService = notificationService,
		AvatarChatService = avatarChatService,
		Analytics = Analytics.new(p),
		SequenceNumbers = {},
		SignalREventTable = {},
		audioDevices = {},
		_localAudioDevices = {},
		BlockStatusChanged = blockStatusChanged,
		AppStorageService = appStorageService or AppStorageService,
		ThirdPartyUserService = thirdPartyUserService,
		CaptureService = captureService,
		AdService = adService,
	}, CoreVoiceManager)

	for _, watchedMessageType in WATCHED_MESSAGE_TYPES do
		self.SignalREventTable[watchedMessageType] = Instance.new("BindableEvent")
	end

	self.shouldThrottleParticipantUpdate = false
	self.participantsStateThrottleTime = 0
	self.lastParticipantsStateUpdate = 0
	self.lastStateUpdateCounter = 0
	if GetFIntThrottleParticipantsUpdateMs() > 0 then
		task.spawn(function()
			local success, result = pcall(function()
				if Players2.LocalPlayer then
					return service:IsVoiceEnabledForUserIdAsync(Players2.LocalPlayer.UserId)
				end
				return false
			end)
			if not success then
				log:debug("Unable to get voice enabled status: ", result)
			elseif result then
				IXPServiceWrapper:LogUserLayerExposure(defineFastString3)
			end
		end)
		self.participantsStateThrottleTime = GetFIntThrottleParticipantsUpdateMs() / 1000
		local success, result = pcall(function()
			return IXPServiceWrapper:GetLayerData(defineFastString3)
		end)
		if success and result and result[defineFastString4] then
			self.shouldThrottleParticipantUpdate = true
		end
	end

	if GetFFlagCoreMicManagerRefactor() then
		self.micManager = MicInputManager.new({
			log = log,
			callbacks = {
				emitGetPermissions = function(p, p2, p3, p4)
					self:emit("GetPermissions", p, p2, p3, p4)
				end,
				emitOnPermissionRequested = function()
					self:emit("OnPermissionRequested")
				end,
				emitOnRequestMicPermissionResolved = function()
					self:emit("OnRequestMicPermissionResolved")
				end,
				emitOnRequestMicPermissionRejected = function()
					self:emit("OnRequestMicPermissionRejected")
				end,
				emitOnShowDataConsentToast = function()
					self:emit("OnShowDataConsentToast")
				end,
				emitOnMicPermissionDeniedToast = function()
					self:emit("OnMicPermissionDeniedToast")
				end,
				emitOnMicFirstUnmutePrivacy = function()
					self:emit("OnMicFirstUnmutePrivacy")
				end,
				getAudioDevices = function()
					return self.audioDevices
				end,
				getSendMuteEvent = function()
					return self:GetSendMuteEvent()
				end,
				isSignalActive = function(userId)
					return self:IsSignalActive(userId)
				end,
				reportVoiceMuteSelf = function(p)
					self.Analytics:reportVoiceMuteSelf(p)
				end,
				getJoinWithVoiceMuteData = function(p)
					return self:JoinWithVoiceMuteData(p)
				end,
				recordExperienceJoinMicPerm = function(p)
					self:RecordExperienceJoinMicPermissionStatus(p)
				end,
				reportJoinFailed = function(p, err)
					self:_reportJoinFailed(p, err or Analytics.ERROR)
				end,
				requestPermissions = function(p)
					return self.PermissionsService:requestPermissions(p)
				end,
				getPassInitErrorInPromiseReject = function()
					return self.options.passInitErrorInPromiseReject
				end,
				onVoiceCapturedDuringVideoCapture = function(p)
					if fFlagEnableVoiceChatMute and self.CaptureService:IsCapturingVideo() then
						self.voiceCapturedDuringVideoCapture = self.voiceCapturedDuringVideoCapture or p
					end
				end,
				getService = function()
					return self.service
				end,
			},
		})
		self.muteChanged = self.micManager.muteChanged
		self.talkingChanged = self.micManager.talkingChanged

		if GetFFlagMicConsumerRegistry() then
			self.hasConsumersChanged = self.micManager.hasConsumersChanged
			self.micManager:SetupDeveloperDeviceTracking()
		end
	end

	return self
end

function CoreVoiceManager:emit(p: string, ...)
	self.eventEmitter:emit(p, ...)
end

function CoreVoiceManager:subscribe(p: string, p2)
	self.eventEmitter:addListener(p, p2)
end

function CoreVoiceManager:unsubscribe(p: string, p2)
	self.eventEmitter:removeListener(p, p2)
end

function CoreVoiceManager:unsubscribeAll()
	self.eventEmitter:removeAllListeners()
end

function CoreVoiceManager:CheckCallStateWithPromise()
	return default:getCallState()
		:andThen(function(p)
			log:trace("Got user call state")

			if p.status ~= Enums.CallStatus.Idle.rawValue() and p.status ~= Enums.CallStatus.Ringing.rawValue() then
				self.isInCall = true
				self.callMutedState = p.muted
				log:trace("Changing call muted state to {}", p.muted)
			end
		end)
		:catch(function(err)
			log:trace("User not in call {}", err)
		end)
end

function CoreVoiceManager:CheckCallState()
	log:trace("Checking user call state")
	local success, result = pcall(function()
		default:getCallState()
			:andThen(function(p)
				log:trace("Got user call state")

				if p.status ~= Enums.CallStatus.Idle.rawValue() and p.status ~= Enums.CallStatus.Ringing.rawValue() then
					self.isInCall = true
					self.callMutedState = p.muted
					log:trace("Changing call muted state to {}", p.muted)
				end
			end)
			:catch(function(err)
				log:trace("User not in call {}", err)
			end)
	end)
	if not success then
		log:debug("Error checking user call state {}", result)
	end
end

function CoreVoiceManager:_GetShowAgeVerificationOverlay(seconds)
	return GetShowAgeVerificationOverlay(
		Utils.bind(self, "GetRequest"),
		tostring(game.GameId),
		tostring(game.PlaceId),
		seconds
	)
end

function CoreVoiceManager:FetchAgeVerificationOverlay(seconds)
	if not self._getShowAgeVerificationOverlayResult then
		if not self._getShowAgeVerificationOverlayPromise then
			self._getShowAgeVerificationOverlayPromise = Promise.new(function(resolve, _)
				self._getShowAgeVerificationOverlayResult = self:_GetShowAgeVerificationOverlay(seconds)
				resolve(self._getShowAgeVerificationOverlayResult)
			end)
		end
		self._getShowAgeVerificationOverlayPromise:await()
	end
	return self._getShowAgeVerificationOverlayResult
end

function CoreVoiceManager:_GetShowPhoneVerificationUpsell(phoneUpsellIxpLayer: string, p: number?)
	local showPhoneVerificationUpsell = GetShowPhoneVerificationUpsell(
		Utils.bind(self, "GetRequest"),
		tostring(game.GameId),
		phoneUpsellIxpLayer,
		p
	)
	return showPhoneVerificationUpsell
end

function CoreVoiceManager:FetchPhoneVerificationUpsell(phoneUpsellIxpLayer: string, p: number?, flag: boolean?)
	if not self._getShowPhoneVerificationUpsellResult then
		self._getShowPhoneVerificationUpsellResult = {}
		self._getShowPhoneVerificationUpsellPromise = {}
	end
	if not self._getShowPhoneVerificationUpsellResult[phoneUpsellIxpLayer] or flag then
		if not self._getShowPhoneVerificationUpsellPromise[phoneUpsellIxpLayer] or flag then
			self._getShowPhoneVerificationUpsellPromise[phoneUpsellIxpLayer] = Promise.new(function(resolve, _)
				local showPhoneVerificationUpsell = self:_GetShowPhoneVerificationUpsell(phoneUpsellIxpLayer, p)
				self._getShowPhoneVerificationUpsellResult[phoneUpsellIxpLayer] = if type(showPhoneVerificationUpsell) == "table" and showPhoneVerificationUpsell.valueProp ~= nil
					then showPhoneVerificationUpsell.valueProp
					else Constants.PHONE_UPSELL_VOICE_CHAT_PROP.None
				resolve()
			end)
		end
		self._getShowPhoneVerificationUpsellPromise[phoneUpsellIxpLayer]:await()
	end
	return self._getShowPhoneVerificationUpsellResult[phoneUpsellIxpLayer]
end

function CoreVoiceManager:DisablePhoneVerificationUpsell()
	self._getShowPhoneVerificationUpsellResult = Cryo.Dictionary.map(
		self._getShowPhoneVerificationUpsellResult,
		function()
			return Constants.PHONE_UPSELL_VOICE_CHAT_PROP.None
		end
	)
end

function CoreVoiceManager:GetNudgeAnalyticsData()
	return Players.LocalPlayer.UserId, self:GetSessionId()
end

function CoreVoiceManager:avatarChatUserAndPlaceSettingsValueOfClientFeatures(clientFeaturesAsync)
	return {
		universePlaceVoiceEnabledSettings = {
			isUniverseEnabledForVoice = self.AvatarChatService:IsEnabled(
				clientFeaturesAsync,
				Enum.AvatarChatServiceFeature.UniverseAudio
			),
			isPlaceEnabledForVoice = self.AvatarChatService:IsEnabled(
				clientFeaturesAsync,
				Enum.AvatarChatServiceFeature.PlaceAudio
			),
			isUniverseEnabledForAvatarVideo = self.AvatarChatService:IsEnabled(
				clientFeaturesAsync,
				Enum.AvatarChatServiceFeature.UniverseVideo
			),
			isPlaceEnabledForAvatarVideo = self.AvatarChatService:IsEnabled(
				clientFeaturesAsync,
				Enum.AvatarChatServiceFeature.PlaceVideo
			),
		},

		voiceSettings = {
			isUserEligible = self.AvatarChatService:IsEnabled(
				clientFeaturesAsync,
				Enum.AvatarChatServiceFeature.UserAudioEligible
			),
			isVoiceEnabled = self.AvatarChatService:IsEnabled(
				clientFeaturesAsync,
				Enum.AvatarChatServiceFeature.UserAudio
			),
			isAvatarVideoEligible = self.AvatarChatService:IsEnabled(
				clientFeaturesAsync,
				Enum.AvatarChatServiceFeature.UserVideoEligible
			),
			isAvatarVideoEnabled = self.AvatarChatService:IsEnabled(
				clientFeaturesAsync,
				Enum.AvatarChatServiceFeature.UserVideo
			),
			isUserVerifiedForVoice = if GetFFlagEnableVoiceSignal()
				then self.AvatarChatService:IsEnabled(
					clientFeaturesAsync,
					Enum.AvatarChatServiceFeature.UserVerifiedForVoice
				)
				else nil,

			isBanned = self.AvatarChatService:IsEnabled(clientFeaturesAsync, Enum.AvatarChatServiceFeature.UserBanned),
			bannedUntil = nil,
		},
	}
end

function CoreVoiceManager:resolveAvatarChatUserAndPlaceSettings()
	local success, clientFeaturesAsync = pcall(self.AvatarChatService.GetClientFeaturesAsync, self.AvatarChatService)

	if not success then
		return nil
	end

	return self:avatarChatUserAndPlaceSettingsValueOfClientFeatures(clientFeaturesAsync)
end

function CoreVoiceManager:GetRequest(p, _)
	local success, result = pcall(function()
		local asyncFullUrl = self.HttpRbxApiService:GetAsyncFullUrl(
			p,
			Enum.ThrottlingPriority.Default,
			Enum.HttpRequestType.Players
		)
		return HttpService:JSONDecode(asyncFullUrl)
	end)
	return success and result
end

function CoreVoiceManager:PostUserVoiceConnectionStatus(isUserVoiceConnected)
	local success = pcall(function()
		local json = HttpService:JSONEncode({ IsUserVoiceConnected = isUserVoiceConnected })

		local httpRbxApiServiceJson = self.HttpRbxApiService:PostAsyncFullUrl(
			Constants.VOICE_URL .. "/v1/user-voice-connection-state",
			json
		)
		return HttpService:JSONDecode(httpRbxApiServiceJson)
	end)
	return success
end

function CoreVoiceManager:GetVoiceAnalyticsData()
	return {
		universeId = game.GameId,
		placeId = game.PlaceId,
		playSessionId = if rbxAnalyticsServiceExposePlaySessionId then RbxAnalyticsService:GetPlaySessionId() else "",

		voiceSessionId = if self.service then self:GetSessionId() else "",
		micAvailability = "",
	}
end

function CoreVoiceManager:RecordExperienceJoinMicPermissionStatus(p)
	local voiceAnalyticsData = self:GetVoiceAnalyticsData()
	if p ~= nil and typeof(p) == "table" then
		if p.status == PermissionsProtocol.Status.AUTHORIZED then
			voiceAnalyticsData.micAvailability = "Granted"
		else
			voiceAnalyticsData.micAvailability = "Denied"
		end
	elseif self.permissionState then
		if self.permissionState == PERMISSION_STATE.LISTEN_AND_TALK then
			voiceAnalyticsData.micAvailability = "Granted"
		else
			voiceAnalyticsData.micAvailability = "Denied"
		end
	end
	self.Analytics:reportVoiceEvents("experienceJoinDeviceMicPermissionEvent", voiceAnalyticsData)
end

function CoreVoiceManager:CheckCaptureMute()
	if GetFFlagEnableVoiceChatMuteForVideoCaptures() then
		return self.CaptureService:IsCapturingVideo()
	end
	return false
end

function CoreVoiceManager:ToggleMuteSome(items, mutedPlayer: boolean, groupType: string, context: string)
	self:ensureInitialized("mute some players")
	self._mutedAnyone = true
	local set = {}
	mutedPlayer = mutedPlayer or self:CheckCaptureMute()
	for _, item in items do
		if VoiceChatService.UseNewAudioApi then
			set[item] = true
			self.mutedPlayers[item] = mutedPlayer
		else
			self.service:SubscribePause(item, mutedPlayer)
		end
		local participant = self.participants[tostring(item)]
		if not participant then
			continue
		end
		participant.isMutedLocally = mutedPlayer
		self.participantsUpdate:Fire(self.participants)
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

	if groupType and context then
		self.Analytics:reportVoiceMuteGroup((self:JoinWithVoiceMuteData({
			groupType = groupType,
			context = context,
			muted = mutedPlayer,
		})))
	end
end

function CoreVoiceManager:GetMutedAnyone()
	return self._mutedAnyone
end

function CoreVoiceManager:RecordGameSettingsOpened()
	if
		fFlagVoiceVolumeControlsEnableVoiceVolumeImpressionsTelemetry
		and voiceVolumeControlsApplyGameSettingsVoiceVolume
		and self._voiceJoinTimestampMs
		and not self._gameSettingsOpenedTimestampMs
	then
		self._gameSettingsOpenedTimestampMs = DateTime.now().UnixTimestampMillis
	end
end

function CoreVoiceManager:ResetVoiceVolumeImpressionsSession()
	if
		fFlagVoiceVolumeControlsEnableVoiceVolumeImpressionsTelemetry
		and voiceVolumeControlsApplyGameSettingsVoiceVolume
	then
		self._voiceJoinTimestampMs = nil
		self._voiceVolumeSliderEligibleAtJoin = false
		self._gameSettingsOpenedTimestampMs = nil
	end
end

function CoreVoiceManager:ReportVoiceVolumeImpressionsIfNeeded()
	if
		not (
			fFlagVoiceVolumeControlsEnableVoiceVolumeImpressionsTelemetry
			and voiceVolumeControlsApplyGameSettingsVoiceVolume
			and self._voiceJoinTimestampMs
			and self._voiceVolumeSliderEligibleAtJoin
		)
	then
		return
	end

	local sliderSeen = self._gameSettingsOpenedTimestampMs ~= nil
	local voiceAnalyticsData = self:GetVoiceAnalyticsData()
	self.Analytics:reportVoiceVolumeImpressions({
		playSessionId = voiceAnalyticsData.playSessionId,
		voiceSessionId = voiceAnalyticsData.voiceSessionId,
		sliderSeen = sliderSeen,
		voiceJoinTimestampMs = self._voiceJoinTimestampMs,
		sliderSeenTimestampMs = self._gameSettingsOpenedTimestampMs,
	})
	self:ResetVoiceVolumeImpressionsSession()
end

function CoreVoiceManager:ToggleMutePlayer(targetUserId: number, context: string)
	self:ensureInitialized("mute player " .. targetUserId)
	self._mutedAnyone = true
	local v
	if VoiceChatService.UseNewAudioApi then
		v = not self.mutedPlayers[targetUserId]
	else
		v = not self.service:IsSubscribePaused(targetUserId)
	end
	local mutedPlayer = v or self:CheckCaptureMute()
	log:trace("Setting mute for {} to {}", Utils.shorten(targetUserId), mutedPlayer)
	if GetFFlagEnableFtuxExitOnMuteToggle() then
		self.onPlayerMuteToggled:Fire()
	end

	if VoiceChatService.UseNewAudioApi then
		self.mutedPlayers[targetUserId] = mutedPlayer
		for k in self.audioDevices do
			if k.Player and k.Player.UserId == targetUserId then
				if enableMutedByLocalUser and k.Player ~= Players.LocalPlayer then
					k.MutedByLocalUser = mutedPlayer
				else
					local participant = self.participants[tostring(targetUserId)]
					local v2 = participant and not participant.isMuted

					k.Active = not mutedPlayer and v2
				end
			end
		end
		self:emit("OnPlayerMuted")
	else
		self.service:SubscribePause(targetUserId, mutedPlayer)
	end

	for _, participant in pairs(self.participants) do
		if participant.userId == targetUserId then
			participant.isMutedLocally = mutedPlayer
			self.participantsUpdate:Fire(self.participants)
		end
	end

	if context then
		self.Analytics:reportVoiceMuteIndividual((self:JoinWithVoiceMuteData({
			targetUserId = tonumber(targetUserId),
			context = context,
			muted = mutedPlayer,
		})))
	end
end

function CoreVoiceManager:MuteAll(mutedPlayer: boolean, context: string)
	self:ensureInitialized("mute all")
	self._mutedAnyone = true
	mutedPlayer = mutedPlayer or self:CheckCaptureMute()
	if VoiceChatService.UseNewAudioApi then
		self.muteAll = mutedPlayer
		log:trace("Setting self mute all to {} context: {}", mutedPlayer, context)
		if defineFastFlag6 and not mutedPlayer then
			table.clear(self.mutedPlayers)
		end

		for k in self.audioDevices do
			if k.Player and k.Player ~= Players.LocalPlayer then
				log:debug("Local muting {} to '{} = {}'", k.Player.Name, k.Active, mutedPlayer)
				if enableMutedByLocalUser then
					k.MutedByLocalUser = mutedPlayer
					if defineFastFlag6 then
						self.mutedPlayers[k.Player.UserId] = mutedPlayer
					end
				else
					local userId = k.Player.UserId
					self.mutedPlayers[userId] = mutedPlayer
					local participant = self.participants[tostring(userId)]
					local v = participant and not participant.isMuted
					k.Active = not mutedPlayer and v
				end
			end
		end
	else
		self.service:SubscribePauseAll(mutedPlayer)
	end

	for _, participant in pairs(self.participants) do
		participant.isMutedLocally = mutedPlayer
		self.participantsUpdate:Fire(self.participants)
	end
	self.muteAllChanged:Fire(mutedPlayer)

	if context then
		self.Analytics:reportVoiceMuteGroup((self:JoinWithVoiceMuteData({
			groupType = Constants.VOICE_GROUP_TYPE.ALL,
			context = context,
			muted = mutedPlayer,
		})))
	end
end

function CoreVoiceManager:FetchVoicePermissions()
	if not self.communicationPermissionsResult then
		local avatarChatUserAndPlaceSettings = self:resolveAvatarChatUserAndPlaceSettings()
		self.communicationPermissionsResult = avatarChatUserAndPlaceSettings
	end
	return self.communicationPermissionsResult
end

function CoreVoiceManager:verifyUniverseAndPlaceCanUseVoice()
	local v
	if GetFFlagAvatarChatServiceEnabled() and GetFFlagVoiceChatServiceManagerUseAvatarChat() then
		v = self:resolveAvatarChatUserAndPlaceSettings()
	else
		v = self:FetchAgeVerificationOverlay()
	end

	if not v then
		self:_reportJoinFailed("invalidResponse", Analytics.ERROR)
		return false
	end

	local universePlaceVoiceEnabledSettings = v.universePlaceVoiceEnabledSettings

	return universePlaceVoiceEnabledSettings
		and universePlaceVoiceEnabledSettings.isPlaceEnabledForVoice
		and universePlaceVoiceEnabledSettings.isUniverseEnabledForVoice
end

function CoreVoiceManager:IsUserInFTUX(): boolean
	if not GetFFlagSeamlessVoiceFTUX() then
		return false
	end
	if GetFFlagCheckUniversePlaceBeforeSuspending() and not self:verifyUniverseAndPlaceCanUseVoice() then
		return false
	end

	local AppStorageService = game:GetService("AppStorageService")
	local isTrue
	local success = pcall(function()
		local seamlessVoiceFTUX = AppStorageService:GetItem("SeamlessVoiceFTUX")
		isTrue = seamlessVoiceFTUX == "true"
	end)

	if not success then
		log:warning("Failed to read FTUX/STUX from AppStorage")
		return false
	end

	local ageVerificationOverlay = self:FetchAgeVerificationOverlay()

	if
		type(ageVerificationOverlay) == "table"
		and ageVerificationOverlay.voiceSettings
		and ageVerificationOverlay.voiceSettings.seamlessVoiceStatus ~= 3
	then
		log:debug("User not eligible for FTUX/STUX")
		return false
	end

	return not isTrue
end

function CoreVoiceManager:isEnableDefaultVoiceOnForPlace()
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end

	return VoiceChatService.UseNewAudioApi or VoiceChatService.EnableDefaultVoice
end

function CoreVoiceManager:verifyPlaceCanUseVoice(universePlaceVoiceEnabledSettings, voiceSettings): boolean
	if not universePlaceVoiceEnabledSettings or not voiceSettings then
		self:_reportJoinFailed("invalidResponse", Analytics.ERROR)
		return false
	end

	if not universePlaceVoiceEnabledSettings.isUniverseEnabledForVoice then
		self:_reportJoinFailed("universeNotEnabled")
		return false
	end

	self:emit("OnUserAndPlaceCanUseVoiceResolved", voiceSettings, universePlaceVoiceEnabledSettings)

	if not universePlaceVoiceEnabledSettings.isPlaceEnabledForVoice then
		self:_reportJoinFailed("placeNotEnabled")
		return false
	end
	if not self:isEnableDefaultVoiceOnForPlace() then
		return false
	end

	return true
end

function CoreVoiceManager:EligibleForFaeUpsell()
	local ageVerificationOverlay = self:FetchAgeVerificationOverlay()
	if not ageVerificationOverlay or type(ageVerificationOverlay) ~= "table" then
		return false
	end
	local flag = ageVerificationOverlay.inExperienceFaeUpsell == FAE_ENABLED
	local isPlaceEnabledForVoice = ageVerificationOverlay.universePlaceVoiceEnabledSettings.isPlaceEnabledForVoice
	return flag and isPlaceEnabledForVoice
end

function CoreVoiceManager:OptUserToJoinVoice()
	log:debug("Opting user to join voice on age verification")
	self.hasOptedToJoinVoiceOnAgeVerification = true
end

function CoreVoiceManager:SetupFAECompleteListener()
	log:debug("Setting up FAE complete listener")
	if game:GetEngineFeature("ChatReconcileAccess") then
		log:debug("Using ChatService ReconcileCommunicationAccessCompleted event")
		self.ChatService.ReconcileCommunicationAccessCompleted:Connect(function()
			log:debug("FAE complete listener triggered, re-fetching voice permissions")

			self.communicationPermissionsResult = nil
			self:FetchVoicePermissions()
			self._getShowAgeVerificationOverlayResult = self:_GetShowAgeVerificationOverlay()

			if self.hasOptedToJoinVoiceOnAgeVerification then
				log:debug("FAE complete listener triggered, attempting voice rejoin")

				if FFlagAgeCheckJoinIntentUnmutes and not self:IsSeamlessVoice() then
					if self:_isValidAgeVerificationOverlayData(self._getShowAgeVerificationOverlayResult) then
						self:emit("OnAgeCheckCompletedWithoutVoice")
					end
					return
				end
				if self:IsSeamlessVoice() then
					log:debug("Opting-in user to voice")

					if FFlagAgeCheckJoinIntentUnmutes then
						self.hasOptedToJoinVoiceOnAgeVerification = false
						self._ageCheckJoinIntentPending = true
					end
					if FFlagFaeEnablesVoiceDevice then
						self:_enableVoiceThenRejoinWhenUserAudioEnabled()
						return
					end
					self.AvatarChatService:EnableVoice()
					self.attemptVoiceRejoin:Fire()
				end
			end
		end)
	end
end

function CoreVoiceManager:ConsumeAgeCheckJoinIntent()
	local ageCheckJoinIntentPending = self._ageCheckJoinIntentPending
	self._ageCheckJoinIntentPending = false
	return ageCheckJoinIntentPending
end

function CoreVoiceManager:_enableVoiceThenRejoinWhenUserAudioEnabled()
	local avatarChatService = self.AvatarChatService
	local function isUserAudioEnabled() -- 2 equivalent calls inferred from this helper
		return avatarChatService:IsEnabled(avatarChatService.ClientFeatures, Enum.AvatarChatServiceFeature.UserAudio)
	end

	if self._userAudioEnabledConnection then
		self._userAudioEnabledConnection:Disconnect()
		self._userAudioEnabledConnection = nil
	end

	local done = false
	local function rejoin() -- 2 equivalent calls inferred from this helper
		if done then
			return
		end
		done = true
		if self._userAudioEnabledConnection then
			self._userAudioEnabledConnection:Disconnect()
			self._userAudioEnabledConnection = nil
		end
		log:debug("UserAudio enabled, attempting voice rejoin")
		self.attemptVoiceRejoin:Fire()
	end

	self._userAudioEnabledConnection = avatarChatService:GetPropertyChangedSignal("ClientFeatures"):Connect(function()
		local userAudioEnabled = isUserAudioEnabled() -- inferred equivalent call
		log:debug("ClientFeatures changed while waiting for UserAudio. UserAudio enabled: {}", userAudioEnabled)
		if userAudioEnabled then
			rejoin() -- inferred equivalent call
		end
	end)

	avatarChatService:EnableVoice()
	if isUserAudioEnabled() then -- inferred equivalent call
		rejoin() -- inferred equivalent call
	else
		log:debug("Waiting for UserAudio before voice rejoin")
	end
end

function CoreVoiceManager:EligibleForAgeCheckToast()
	local ageVerificationOverlay = self:FetchAgeVerificationOverlay()
	if not ageVerificationOverlay or type(ageVerificationOverlay) ~= "table" then
		return false
	end
	local isPlaceEnabledForVoice = ageVerificationOverlay.universePlaceVoiceEnabledSettings.isPlaceEnabledForVoice
	local flag = ageVerificationOverlay.inExperienceFaeUpsell == FAE_SETTINGS_TOAST
	return isPlaceEnabledForVoice and self:isEnableDefaultVoiceOnForPlace() and flag
end

function CoreVoiceManager:userAndPlaceCanUseVoice()
	if
		self.ThirdPartyUserService ~= nil
		and self.ThirdPartyUserService:IsChatRestrictionSupported()
		and self.ThirdPartyUserService:GetVoiceChatRestrictionStatus() ~= Enum.ChatRestrictionStatus.NotRestricted
	then
		return false
	end

	local communicationPermissionsResult
	if GetFFlagAvatarChatServiceEnabled() and GetFFlagVoiceChatServiceManagerUseAvatarChat() then
		communicationPermissionsResult = self:resolveAvatarChatUserAndPlaceSettings()
	else
		communicationPermissionsResult = GetShowAgeVerificationOverlay(
			Utils.bind(self, "GetRequest"),
			tostring(game.GameId),
			tostring(game.PlaceId)
		)
	end

	if not communicationPermissionsResult then
		self:_reportJoinFailed("invalidResponse", Analytics.ERROR)
		return false
	end

	if self.options.forceVoiceEnabled then
		communicationPermissionsResult.voiceSettings.isVoiceEnabled = true
		log:debug("bypassing voice permissions check")
	end

	local universePlaceVoiceEnabledSettings = communicationPermissionsResult.universePlaceVoiceEnabledSettings
	local voiceSettings = communicationPermissionsResult.voiceSettings
	log:trace("Voice settings endpoint returned {}", communicationPermissionsResult)

	if not self:verifyPlaceCanUseVoice(universePlaceVoiceEnabledSettings, voiceSettings) then
		return false
	end

	if GetFFlagEnableVoiceSignal() then
		self.communicationPermissionsResult = communicationPermissionsResult
		local now = GetFFlagEnableInExpPhoneVoiceUpsellEntrypoints() and os.time()

		local v = GetFFlagEnableInExpPhoneVoiceUpsellEntrypoints()
			and not self:UserVoiceEnabled()
			and not voiceSettings.isUserVerifiedForVoice
		if v then
			v = true
			local phoneVerificationUpsell = self:FetchPhoneVerificationUpsell(Constants.IN_EXP_PHONE_UPSELL_IXP_LAYER)
			if phoneVerificationUpsell ~= Constants.PHONE_UPSELL_VOICE_CHAT_PROP.VoiceChat then
				v = now and self:FetchPhoneVerificationUpsell(
					Constants.EXIT_CONFIRMATION_PHONE_UPSELL_IXP_LAYER,
					now
				) == Constants.PHONE_UPSELL_VOICE_CHAT_PROP.VoiceChat
			end
		end

		if self:UserEligibleForInExperienceUpsell() or v then
			self:ChangeVoiceJoinProgress(VOICE_JOIN_PROGRESS.Suspended)
		end
		local voiceConnectCookie = self:GetVoiceConnectCookie()
		local hasSeamlessVoiceFeature = self:HasSeamlessVoiceFeature(Constants.SeamlessVoiceFeatures.DeferConnection)

		local isFalse = self:IsSeamlessVoice() and voiceConnectCookie == "false"
		if hasSeamlessVoiceFeature and voiceConnectCookie == "" or isFalse then
			self:ChangeVoiceJoinProgress(VOICE_JOIN_PROGRESS.Suspended)
		elseif self:EligibleForFaeUpsell() then
			log:debug("Suspending voice join for FAE Eligible user")
			self:ChangeVoiceJoinProgress(VOICE_JOIN_PROGRESS.Suspended)
			self:SetupFAECompleteListener()
		end

		task.spawn(function()
			local ageVerificationOverlay = self:FetchAgeVerificationOverlay()
			if FFlagReactiveVoiceRestrictionsUFR then
				self:emit("OnJoinAgeVerificationOverlayFetched", ageVerificationOverlay)
			end
		end)
	end

	if not voiceSettings.isVoiceEnabled then
		self:_reportJoinFailed("userNotEnabled")
	end
	return voiceSettings.isVoiceEnabled
end

function CoreVoiceManager:voicePermissionGranted(p): boolean
	if typeof(p) == "table" then
		return p.status == PermissionsProtocol.Status.AUTHORIZED or not Cryo.List.find(
			p.missingPermissions,
			PermissionsProtocol.Permissions.MICROPHONE_ACCESS
		)
	end
	return p == PermissionsProtocol.Status.AUTHORIZED
end

function CoreVoiceManager:RawGetPermissions(p)
	return Promise.new(function(resolve, _)
		local function fn(p)
			resolve(p)
		end
		self:emit("GetPermissions", fn, p, true, true)
	end)
end

function CoreVoiceManager:requestMicPermission()
	if GetFFlagCoreMicManagerRefactor() then
		return self.micManager:RequestMicPermission()
	end

	if GetFFlagDebugVoiceChatMicPermissionCliBypass() then
		self.permissionState = PERMISSION_STATE.LISTEN_AND_TALK
		return Promise.resolve()
	end
	if self.permissionPromise then
		log:trace("PermissionProtocol already invoked")

		return self.permissionPromise
	end
	local list = { PermissionsProtocol.Permissions.MICROPHONE_ACCESS }

	local permissions = self.PermissionsService:requestPermissions(list)

	self.permissionPromise = permissions:andThen(function(p)
		self:RecordExperienceJoinMicPermissionStatus(p)
		if not p and not p.status then
			log:debug("No permission response, rejecting access")
			self:_reportJoinFailed("noPermissionResponse", Analytics.ERROR)
			if self.options.passInitErrorInPromiseReject then
				return Promise.reject({ code = "INIT_ERROR_NO_PERM_RESPONSE" })
			end
			return Promise.reject()
		end
		log:debug("Permission status {}", p.status)

		local flag = p.status == PermissionsProtocol.Status.AUTHORIZED
		if self.options.passInitErrorInPromiseReject and not flag then
			return Promise.reject({ code = "INIT_ERROR_PERM_NOT_GRANTED" })
		end
		return flag and Promise.resolve() or Promise.reject()
	end)
		:andThen(function()
			self:emit("OnRequestMicPermissionResolved")
			return Promise.resolve()
		end)
		:catch(function()
			self:emit("OnRequestMicPermissionRejected")
			if self.options.passInitErrorInPromiseReject then
				return Promise.reject({ code = "INIT_ERROR_MIC_PERM_REJECTED" })
			end
			return Promise.reject()
		end)
	return self.permissionPromise
end

function CoreVoiceManager:JoinByGroupIdToken(previousGroupId, previousMutedState)
	self.previousGroupId = previousGroupId
	self.previousMutedState = previousMutedState
	return self.service:JoinByGroupIdToken(previousGroupId, previousMutedState)
end

function CoreVoiceManager:EnableVoice()
	log:trace("Enabling voice")

	self.AvatarChatService:GetPropertyChangedSignal("ClientFeatures"):Once(function()
		self.attemptVoiceRejoin:Fire()
	end)
	self.AvatarChatService:EnableVoice()
end

function CoreVoiceManager:ChangeVoiceJoinProgress(voiceJoinProgress)
	self.VoiceJoinProgress = voiceJoinProgress
	self.VoiceJoinProgressChanged:Fire(self.VoiceJoinProgress)
end

function CoreVoiceManager:setOptions(options)
	self.options = options
end

function CoreVoiceManager:ShouldShowJoinVoiceOnDisconnect()
	return self:IsSeamlessVoice() and self.VoiceJoinProgress == VOICE_JOIN_PROGRESS.Suspended
end

function CoreVoiceManager:IsSeamlessVoice(): boolean
	if GetFFlagFixSeamlessVoiceIntegrationWithPrivateVoice() and not self.options.allowSeamlessVoice then
		return false
	end
	local ageVerificationOverlay = self:FetchAgeVerificationOverlay()

	if
		type(ageVerificationOverlay) ~= "table"
		or not ageVerificationOverlay
		or not ageVerificationOverlay.voiceSettings
	then
		return false
	end

	if GetFFlagCheckUniversePlaceBeforeSuspending() and not self:verifyUniverseAndPlaceCanUseVoice() then
		return false
	end

	local seamlessVoiceStatus = ageVerificationOverlay.voiceSettings.seamlessVoiceStatus
	return seamlessVoiceStatus == Constants.SeamlessVoiceStatus.EnabledExistingUser
		or seamlessVoiceStatus == Constants.SeamlessVoiceStatus.EnabledNewUser
end

function CoreVoiceManager:HasSeamlessVoiceFeature(deferConnection)
	if not self.options.allowSeamlessVoice or not self:verifyUniverseAndPlaceCanUseVoice() then
		return false
	end

	local ageVerificationOverlay = self:FetchAgeVerificationOverlay()
	if not self:_isValidAgeVerificationOverlayData(ageVerificationOverlay) then
		return false
	end

	local seamlessVoiceVariant = ageVerificationOverlay.voiceSettings.seamlessVoiceVariant
	if not seamlessVoiceVariant then
		return false
	end

	if GetFFlagEnableSeamlessVoiceFeature() then
		if type(deferConnection) == "string" then
			deferConnection = { deferConnection }
		end

		if GetFFlagEnableSeamlessVoiceFeature(deferConnection) then
			local jsonDecode = Utils.jsonDecode(seamlessVoiceVariant)
			local set = {}
			for _, key in pairs(jsonDecode) do
				set[key] = true
			end

			if
				#deferConnection == 1
				and deferConnection[1] == Constants.SeamlessVoiceFeatures.ConnectDisconnect
				and seamlessVoiceVariant == Constants.SeamlessVoiceVariants.OnlyConnectDisconnect
			then
				return true
			end

			for _, key in pairs(deferConnection) do
				if not set[key] then
					return false
				end
			end
			return true
		end
	else
		local functions = {
			[Constants.SeamlessVoiceFeatures.ConnectDisconnect] = function(p): boolean
				return p ~= Constants.SeamlessVoiceVariants.Control
			end,
			[Constants.SeamlessVoiceFeatures.HearingWithoutMicPermissions] = function(p): boolean
				return p == Constants.SeamlessVoiceVariants.HearingWithoutMicPermissions
			end,
		}

		local fn = functions[deferConnection]
		if fn then
			return fn(seamlessVoiceVariant)
		end
	end

	return false
end

function CoreVoiceManager:IsNewSeamlessVoiceUserDisconnect()
	if not self.options.allowSeamlessVoice or not self:verifyUniverseAndPlaceCanUseVoice() then
		return false
	end

	local ageVerificationOverlay = self:FetchAgeVerificationOverlay()
	if not self:_isValidAgeVerificationOverlayData(ageVerificationOverlay) then
		return false
	end

	local seamlessVoiceStatus = ageVerificationOverlay.voiceSettings.seamlessVoiceStatus
	if seamlessVoiceStatus ~= Constants.SeamlessVoiceStatus.EnabledNewUser then
		return false
	end

	local success, result = pcall(function()
		return self.AppStorageService:GetItem(Constants.SEAMLESS_VOICE_FTUX_KEY)
	end)

	return success and result == "false"
end

function CoreVoiceManager:_isValidAgeVerificationOverlayData(p)
	return type(p) == "table" and p and p.voiceSettings
end

function CoreVoiceManager:UserInInExperienceUpsellTreatment(): boolean
	local ageVerificationOverlay = self:FetchAgeVerificationOverlay()
	if not ageVerificationOverlay then
		return false
	end

	local showVoiceInExperienceUpsellVariant = ageVerificationOverlay.showVoiceInExperienceUpsellVariant
	return showVoiceInExperienceUpsellVariant == Constants.IN_EXP_UPSELL_VARIANT.VARIANT1
		or showVoiceInExperienceUpsellVariant == Constants.IN_EXP_UPSELL_VARIANT.VARIANT2
		or showVoiceInExperienceUpsellVariant == Constants.IN_EXP_UPSELL_VARIANT.VARIANT3
end

function CoreVoiceManager:UserOnlyEligibleForVoice()
	local communicationPermissionsResult = self.communicationPermissionsResult
	if
		not communicationPermissionsResult
		or not communicationPermissionsResult.voiceSettings
		or not communicationPermissionsResult.universePlaceVoiceEnabledSettings
	then
		self:FetchVoicePermissions()
		communicationPermissionsResult = self.communicationPermissionsResult
	end
	return communicationPermissionsResult.voiceSettings.isUserVerifiedForVoice
		and not communicationPermissionsResult.voiceSettings.isVoiceEnabled
		and communicationPermissionsResult.universePlaceVoiceEnabledSettings.isPlaceEnabledForVoice
end

function CoreVoiceManager:UserOnlyEligibleForVoiceViaOverlay()
	local ageVerificationOverlay = self:FetchAgeVerificationOverlay()
	if not self:_isValidAgeVerificationOverlayData(ageVerificationOverlay) then
		return false
	end

	return ageVerificationOverlay.voiceSettings.isVerifiedForVoice
		and not ageVerificationOverlay.voiceSettings.isVoiceEnabled
		and ageVerificationOverlay.universePlaceVoiceEnabledSettings.isPlaceEnabledForVoice
end

function CoreVoiceManager:UserVoiceEnabled()
	local communicationPermissionsResult = self.communicationPermissionsResult
	if
		not communicationPermissionsResult
		or not communicationPermissionsResult.voiceSettings
		or not communicationPermissionsResult.universePlaceVoiceEnabledSettings
	then
		return false
	end
	return communicationPermissionsResult.voiceSettings.isVoiceEnabled
		and communicationPermissionsResult.universePlaceVoiceEnabledSettings.isPlaceEnabledForVoice
end

function CoreVoiceManager:UserEligibleForInExperienceUpsell()
	local userOnlyEligibleForVoice = self:UserOnlyEligibleForVoice()

	if not userOnlyEligibleForVoice then
		return false
	end

	if GetFFlagEnableVoiceSignal() then
		local userInInExperienceUpsellTreatment = self:UserInInExperienceUpsellTreatment()
		return userOnlyEligibleForVoice and userInInExperienceUpsellTreatment
	end

	local ageVerificationOverlay = self:FetchAgeVerificationOverlay()

	return userOnlyEligibleForVoice and ageVerificationOverlay and ageVerificationOverlay.showVoiceInExperienceUpsell
end

function CoreVoiceManager:canUseServiceAsync()
	if FFlagSkipVoiceInTeamCreateViewer and RunService:IsTeamCreateViewer() then
		if self.options.passInitErrorInPromiseReject then
			return Promise.reject({ code = "INIT_ERROR_CONTEXT_NOT_ENABLED" })
		end
		return Promise.reject()
	end

	if self.available ~= nil or not game:GetEngineFeature("VoiceChatSupported") then
		log:debug("Voice Chat is not Available, rejecting canUseService promise")
		if self.options.passInitErrorInPromiseReject then
			return Promise.reject({ code = "INIT_ERROR_VOICE_NOT_SUPPORTED" })
		end
		return Promise.reject()
	end

	if not self.canUseServicePromise then
		self.canUseServicePromise = Promise.defer(function(callback, callback2)
			local canUseServiceResult = self:userAndPlaceCanUseVoice()
			if GetFFlagFixSeamlessVoiceIntegrationWithPrivateVoice() then
				self.canUseServiceResult = canUseServiceResult
				self:emit("OnCanUseServiceResult", canUseServiceResult)
			end
			if GetFFlagEnableVoiceSignal() and self.VoiceJoinProgress == VOICE_JOIN_PROGRESS.Suspended then
				log:debug("Place is voice enabled but user is not, delaying voice rejection")
				self.attemptVoiceRejoin.Event:Wait()
				log:debug("Attempting voice rejoin")

				self.communicationPermissionsResult.voiceSettings.isVoiceEnabled = true
				self.userEligible = true
				self.initializedPostSuspension = true
				callback()
				self:ChangeVoiceJoinProgress(VOICE_JOIN_PROGRESS.Joining)
				return
			elseif not canUseServiceResult then
				log:info("Voice access denied")

				self.available = VOICE_CHAT_AVAILABILITY.UserNotAvailable
				if self.options.passInitErrorInPromiseReject then
					callback2({ code = "INIT_ERROR_USER_NOT_AVAILABLE" })
					return
				end
				callback2()
				return
			end
			if
				game:GetEngineFeature("VoiceChatEnabledRccProperties")
				and (
					not VoiceChatService.VoiceChatEnabledForUniverseOnRcc
					or not VoiceChatService.VoiceChatEnabledForPlaceOnRcc
				)
			then
				log:debug(
					"Disabling voice chat due to RCC Response. Universe: {}, Place: {}",
					VoiceChatService.VoiceChatEnabledForUniverseOnRcc,
					VoiceChatService.VoiceChatEnabledForPlaceOnRcc
				)

				if not VoiceChatService.VoiceChatEnabledForUniverseOnRcc then
					self:_reportJoinFailed("universeNotEnabled")
				elseif not VoiceChatService.VoiceChatEnabledForPlaceOnRcc then
					self:_reportJoinFailed("placeNotEnabled")
				end

				self.available = VOICE_CHAT_AVAILABILITY.PlaceNotAvailable
				if self.options.passInitErrorInPromiseReject then
					callback2({ code = "INIT_ERROR_PLACE_NOT_AVAILABLE" })
					return
				end
				callback2()
				return
			end

			if defineFastFlag2 then
				IXPServiceWrapper:WaitForInitialization()
				local success, result = pcall(function()
					return IXPServiceWrapper:GetLayerData(defineFastString)
				end)
				if success and result and result[defineFastString2] ~= nil then
					self.userEligible = result[defineFastString2]
					IXPServiceWrapper:LogUserLayerExposure(defineFastString)
				end

				if self.userEligible then
					callback()
				elseif self.options.passInitErrorInPromiseReject then
					callback2({ code = "INIT_ERROR_IXP_NOT_ELIGIBLE" })
				else
					callback2()
				end
			else
				self.userEligible = true
				callback()
			end
		end):andThen(function()
			return self:requestMicPermission()
		end)
	end
	return self.canUseServicePromise
end

function CoreVoiceManager:_setRecentUserState(p, userId)
	local v = self.recentUsersInteractionData[tostring(p)] or {}
	local joined = Cryo.Dictionary.join(v, userId)

	self.recentUsersInteractionData = Cryo.Dictionary.join(self.recentUsersInteractionData, {
		[tostring(p)] = joined,
	})
end

function CoreVoiceManager:getRecentUsersInteractionData()
	self:_updateRecentUsersInteractionData()
	return self.recentUsersInteractionData
end

function CoreVoiceManager:GetSignalREvent(key)
	local signalREvent = self.SignalREventTable[key]
	return signalREvent.Event
end

function CoreVoiceManager:StartModerationSignal()
	if not self.playerModeratedConnection then
		local participantModeratedFromVoice = self:GetSignalREvent("ParticipantModeratedFromVoice")
		self.playerModeratedConnection = participantModeratedFromVoice:Connect(function()
			log:debug("User Moderated")
			self.previousSessionId = self.service:GetSessionId()
			self:emit("OnPlayerModerated")
			if GetFFlagVoiceChatClientRewriteMasterLua() then
				VoiceChatService:notifyServerACSCleanup()
				VoiceChatService:leaveVoice()
			else
				VoiceChatService:notifyServerACSCleanup()
				self.service:Leave()
			end
		end)
	end
end

function CoreVoiceManager:LeaveVoiceForRestriction()
	if not self.service then
		return
	end
	self.previousSessionId = self.service:GetSessionId()
	VoiceChatService:notifyServerACSCleanup()
	if GetFFlagVoiceChatClientRewriteMasterLua() then
		VoiceChatService:leaveVoice()
	else
		self.service:Leave()
	end
end

function CoreVoiceManager:StopModerationSignal()
	if self.playerModeratedConnection then
		self.playerModeratedConnection:Disconnect()
		self.playerModeratedConnection = nil
	end
end

function CoreVoiceManager:_updateRecentUsersInteractionData()
	local now = os.time()
	local nones = {}

	if self.recentUsersInteractionData then
		for k, v in pairs(self.recentUsersInteractionData) do
			local participant
			if defineFastFlag then
				participant = self.participants[tostring(k)]
			else
				participant = self.participants[k]
			end
			local v2 = GetFFlagClearUserFromRecentVoiceDataOnLeave() and not Players:GetPlayerByUserId(tonumber(k))
			local flag = now - v.lastHeardTime >= GetFIntVoiceUsersInteractionExpiryTimeSeconds()
			local v3 = not participant or participant.isMuted

			if flag and v3 or v2 then
				nones[k] = Cryo.None
			end
		end

		self.recentUsersInteractionData = Cryo.Dictionary.join(self.recentUsersInteractionData, nones)
	end
end

function CoreVoiceManager:SetupParticipantListeners()
	self:ensureInitialized("setup participant listeners")
	if not self.participants then
		self.participants = {}
		self.recentUsersInteractionData = {}
		self.updatedParticipants = {}

		self.participantConnection = self.service.ParticipantsStateChanged:Connect(
			function(list, list2, list3)
				log:trace("Participants state changed")

				for _, item in ipairs(list) do
					if
						not GetFFlagClearUserFromRecentVoiceDataOnLeave()
						and not self.participants[tostring(item)].isMuted
					then
						self:_setRecentUserState(item, { lastHeardTime = os.time() })
					end

					self.participants[tostring(item)] = nil
					self.participantLeft:Fire(self.participants, item)
					self:emit("OnVoiceParticipantRemoved", item)
				end
				for _, item in ipairs(list2) do
					self.participantJoined:Fire(self.participants, item)
					self:emit("OnVoiceParticipantAdded", item)
				end
				for _, item in pairs(list3) do
					local userId = item.userId

					local participant
					if defineFastFlag then
						participant = self.participants[tostring(userId)]
					else
						participant = self.participants[userId]
					end

					if not item.isMuted or participant and not participant.isMuted then
						self:_setRecentUserState(userId, {
							lastHeardTime = os.time(),
							player = if GetFFlagFixGetPlayerByUserIdStringCast()
								then Players:GetPlayerByUserId(tonumber(userId))
								else Players:GetPlayerByUserId(userId),
						})
					end
					if not participant or participant.isMuted ~= item.isMuted then
						self:emit("OnVoiceParticipantToggleMuted", userId, item.isMuted)
					end

					if VoiceChatService.UseNewAudioApi then
						item.isMutedLocally = not not self.mutedPlayers[userId]
					end

					if VoiceChatService.UseNewAudioApi then
						if self.mutedPlayers[userId] then
							item.isMutedLocally = not not self.mutedPlayers[userId]
						else
							item.isMutedLocally = item.isMutedLocally
						end
					end

					if FFlagEnablePartyVoiceChangersInLua and VoiceChatService.UseNewAudioApi then
						if self.voiceChangerActivePlayers[userId] then
							item.isVoiceChangerActive = self.voiceChangerActivePlayers[userId]
						else
							item.isVoiceChangerActive = item.isVoiceChangerActive
						end
					end

					if self.muteAll then
						item.isMutedLocally = true
					end

					self.participants[tostring(userId)] = item
					if GetFFlagBatchVoiceParticipantsUpdates() then
						self.updatedParticipants[tostring(userId)] = item
					end

					if fFlagEnableVoiceChatMute and self.CaptureService:IsCapturingVideo() then
						self.voiceCapturedDuringVideoCapture = self.voiceCapturedDuringVideoCapture
							or item.isSignalActive
					end
				end

				self:_updateRecentUsersInteractionData()

				if self.shouldThrottleParticipantUpdate then
					local now = tick()

					if now - self.lastParticipantsStateUpdate >= self.participantsStateThrottleTime and #list3 > 0 then
						self.lastParticipantsStateUpdate = now
						self.participantsUpdate:Fire(
							if GetFFlagBatchVoiceParticipantsUpdates() then self.updatedParticipants else self.participants
						)
						self.updatedParticipants = {}
					elseif #list3 > 0 then
						local duration = self.participantsStateThrottleTime - (now - self.lastParticipantsStateUpdate)
						self.lastStateUpdateCounter = (self.lastStateUpdateCounter + 1) % 100
						local lastStateUpdateCounter = self.lastStateUpdateCounter
						task.wait(duration)
						if lastStateUpdateCounter == self.lastStateUpdateCounter then
							self.participantsUpdate:Fire(
								if GetFFlagBatchVoiceParticipantsUpdates() then self.updatedParticipants else self.participants
							)
							self.updatedParticipants = {}
						end
					end
				elseif #list3 > 0 then
					self.participantsUpdate:Fire(
						if GetFFlagBatchVoiceParticipantsUpdates() then self.updatedParticipants else self.participants
					)
					self.updatedParticipants = {}
				end
			end
		)

		local fFlagCoreMicManagerRefactor = GetFFlagMicConsumerRegistry() and GetFFlagCoreMicManagerRefactor()

		local function onStateChanged(oldState, newState)
			self:emit("OnStateChanged", oldState, newState)

			local isFailed = newState == Enum.VoiceChatState.Failed
			local isJoining = newState == Enum.VoiceChatState.Joining
			local isLeaving = newState == Enum.VoiceChatState.Leaving
			local isEnded = newState == Enum.VoiceChatState.Ended
			local localMuted = self.service:IsPublishPaused()
			if FFlagMicSyncVoiceDeviceAcrossRejoin then
				self:_registerVoiceChatConsumerOnJoined(newState)
				isJoining, localMuted = self:_applyVoiceRejoinMicState(newState, isJoining, localMuted)
			end

			if localMuted ~= self.localMuted and not isFailed and not isJoining and not isLeaving and not isEnded then
				self.localMuted = localMuted
				self.muteChanged:Fire(localMuted)
			elseif isJoining or isLeaving or isEnded then
				self.localMuted = nil
			end

			if
				GetFFlagVoiceChatClientRewriteMasterLua()
				and newState == Enum.VoiceChatState.Joined
				and self.isInCall
				and localMuted ~= self.callMutedState
			then
				log:debug("In call, setting local muted to call muted state {}", self.callMutedState)
				self:ToggleMic("InitInCall")
			end

			if defineFastFlag4 and newState == Enum.VoiceChatState.Joined then
				self:StartModerationSignal()
			end

			if newState == Enum.VoiceChatState.Joined then
				self:_syncLocalAudioDeviceActive()
			end

			if newState == Enum.VoiceChatState.Leaving then
				if not self.previousGroupId then
					self.previousGroupId = self.service:GetGroupId()
				end
				self.previousMutedState = self.service:IsPublishPaused()
			end
			if newState == Enum.VoiceChatState.Ended or isFailed then
				self.participants = {}
				self.localMuted = nil
				if fFlagCoreMicManagerRefactor then
					self.micManager:UnregisterConsumer("voice_chat")
				end
				if FFlagMicIndicatorRequiresVoiceDevice then
					self:_clearVoiceConsumerDevice()
				end
				if defineFastFlag5 then
					self._voiceVolumeEligibilityReported = false
				end
				self.participantsUpdate:Fire(self.participants)
				if defineFastFlag4 then
					self:StopModerationSignal()
				end
				self:_syncLocalAudioDeviceActive()
				if isFailed then
					log:debug("State Changed to Failed. Reason: {}", self.service:GetAndClearCallFailureMessage())
				end

				if
					oldState == Enum.VoiceChatState.Joining
					or oldState == Enum.VoiceChatState.JoiningRetry
					or oldState == Enum.VoiceChatState.Joined
				then
					if newState == Enum.VoiceChatState.Ended then
						log:debug("State Changed to Ended from {}", oldState)
					end
					if not self:IsSeamlessVoice() or self:GetVoiceConnectCookieValue() then
						self:emit("OnRetryRequested")
					end
				end

				if
					fFlagVoiceVolumeControlsEnableVoiceVolumeImpressionsTelemetry
					and voiceVolumeControlsApplyGameSettingsVoiceVolume
				then
					self:ReportVoiceVolumeImpressionsIfNeeded()
				end
			end

			if
				GetFFlagEnableVoiceSignal()
				and self.VoiceJoinProgress == VOICE_JOIN_PROGRESS.Joining
				and newState == Enum.VoiceChatState.Joined
			then
				self:ChangeVoiceJoinProgress(VOICE_JOIN_PROGRESS.Joined)
				self:emit("OnVoiceJoin")
			end

			if
				fFlagVoiceVolumeControlsEnableVoiceVolumeImpressionsTelemetry
				and voiceVolumeControlsApplyGameSettingsVoiceVolume
				and newState == Enum.VoiceChatState.Joined
			then
				self._voiceJoinTimestampMs = DateTime.now().UnixTimestampMillis
				self._voiceVolumeSliderEligibleAtJoin = VoiceVolumeControlsEligibility.isVoiceChatVolumeSliderVisible(
					true,
					VoiceChatService.UseNewAudioApi
				)
			end

			if
				defineFastFlag5
				and voiceVolumeControlsApplyGameSettingsVoiceVolume
				and newState == Enum.VoiceChatState.Joined
				and not self._voiceVolumeEligibilityReported
			then
				local success, result = pcall(function()
					return UserSettings():GetService("UserGameSettings").VoiceChatVolume
				end)
				local useNewAudioApi = VoiceChatService.UseNewAudioApi
				local creatorVoiceVolumeControlsEnabled = VoiceVolumeControlsEligibility.isCreatorVoiceVolumeControlsEnabled()
				local voiceAnalyticsData = self:GetVoiceAnalyticsData()
				self.Analytics:reportVoiceVolumeEligibility({
					playSessionId = voiceAnalyticsData.playSessionId,
					voiceSessionId = voiceAnalyticsData.voiceSessionId,
					voiceChatVolume = if success then result else nil,
					usesNewAudioApi = useNewAudioApi,
					enablesVoiceVolumeControls = creatorVoiceVolumeControlsEnabled,
					isEligible = VoiceVolumeControlsEligibility.isVoiceChatVolumeSliderVisible(true, useNewAudioApi),
				})
				self._voiceVolumeEligibilityReported = true
			end
		end

		if self.service.VoiceChatState and self.service.VoiceChatState == Enum.VoiceChatState.Joined then
			log:debug("Joined voice chat {}", self.service.VoiceChatState)
			onStateChanged(nil, Enum.VoiceChatState.Joined)
		end
		self.stateConnection = self.service.StateChanged:Connect(onStateChanged)

		if GetFFlagCoreMicManagerRefactor() then
			self.micManager:SetupMicActivityListener(self.service)

			if GetFFlagMicConsumerRegistry() and FFlagMicIndicatorRequiresVoiceDevice then
				self:_registerVoiceConsumerWhenDeviceReady()
			elseif GetFFlagMicConsumerRegistry() then
				local localPlayer = Players.LocalPlayer

				local audioDeviceInput
				if not localPlayer then
					audioDeviceInput = nil
				elseif FFlagFindVoiceChatDeviceByTag then
					audioDeviceInput = findLocalVoiceChatAudioDeviceInput(localPlayer) -- inferred equivalent call
				else
					audioDeviceInput = localPlayer:FindFirstChildOfClass("AudioDeviceInput")
				end
				self.micManager:RegisterConsumer({
					id = "voice_chat",
					consumerType = "VoiceChat",
					device = audioDeviceInput,
				})
			end
		elseif fFlagUseAudioAnalyzer and VoiceChatService.UseNewAudioApi then
			if not self.localMeteringTask then
				self.localMeteringTask = task.spawn(function()
					while true do
						self:UpdateLocalMetering()
						task.wait()
					end
				end)
			end
		elseif self.service:GetVoiceChatApiVersion() >= MIN_VOICE_CHAT_API_VERSION_LOCAL_MIC_ACTIVITY then
			self.micConnection = self.service.PlayerMicActivitySignalChange:Connect(function(p)
				if fFlagEnableVoiceChatMute and self.CaptureService:IsCapturingVideo() then
					self.voiceCapturedDuringVideoCapture = self.voiceCapturedDuringVideoCapture or p.isActive
				end

				self.isTalking = p.isActive
				if GetFFlagLocalMutedNilFix() then
					if self.localMuted == false then
						self.talkingChanged:Fire(self.isTalking)
					end
				elseif not self.localMuted then
					self.talkingChanged:Fire(self.isTalking)
				end
			end)
		end

		if GetFFlagLuaConsumePlayerModerated() then
			self:StartModerationSignal()
		elseif game:GetEngineFeature("VoiceChatServicePlayerModeratedEvent") then
			self.playerModeratedConnection = self.service.LocalPlayerModerated:connect(function()
				log:debug("User Moderated old")
				self.previousSessionId = self.service:GetSessionId()
				self:emit("OnPlayerModerated")
				if GetFFlagVoiceChatClientRewriteMasterLua() then
					VoiceChatService:leaveVoice()
				else
					self.service:Leave()
				end
			end)
		end
		log:trace("Setting up voice nudge handlers")
		local voiceToxicityModal = self:GetSignalREvent("VoiceToxicityModal")
		self.voiceToxicityModalConnection = voiceToxicityModal:Connect(function(p)
			self.Analytics:reportReceivedNudge(p, self:GetNudgeAnalyticsData())
			self:emit("OnVoiceToxicityModal")
		end)

		local voiceToxicityToast = self:GetSignalREvent("VoiceToxicityToast")
		self.VoiceToxicityToastConnection = voiceToxicityToast:Connect(function(p)
			self.Analytics:reportReceivedNudge(p, self:GetNudgeAnalyticsData())
			self:emit("OnVoiceToxicityToast")
		end)
		if GetFFlagEnableVoiceReverseNudge() then
			log:trace("Setting up voice reverse nudge handlers")
			local voiceReverseNudgeIconColorChange = self:GetSignalREvent("VoiceReverseNudgeIconColorChange")
			self.voiceReverseNudgeConnection = voiceReverseNudgeIconColorChange:Connect(function(p)
				self:emit("OnVoiceReverseNudgeIconColorChange", p)
			end)
		end

		self.blockConnection = self.BlockStatusChanged:Connect(function(p: number, flag: boolean)
			if flag then
				if self.participants[tostring(p)] then
					log:debug("Blocking {}", Utils.shorten(p))
					self.service:SubscribeBlock(p)
				end
			else
				log:debug("UnBlocking {}", Utils.shorten(p))
				self.service:SubscribeUnblock(p)
			end
		end)

		if VoiceChatService.UseNewAudioApi then
			self:hookupAudioDeviceInputListener()
		end

		if self.service.TempSetMicMutedToggleMic then
			self.tempSetMicMutedToggleMicConnection = self.service.TempSetMicMutedToggleMic:connect(function()
				self:ToggleMic("TempSetMicMutedToggleMic")
			end)
		end

		if fFlagEnableVoiceChatMute then
			self.videoCaptureInProgressConnection = self.CaptureService.VideoCaptureInProgress:connect(
				function(flag: boolean)
					if flag then
						self.voiceCapturedDuringVideoCapture = false
					else
						self.TelemetryService:LogEvent(v, {
							customFields = { voiceCaptured = self.voiceCapturedDuringVideoCapture },
						})
					end
				end
			)
		end
	end
end

local promise
function CoreVoiceManager:CheckAudioInputExists()
	log:trace("Checking for AudioDeviceInput")
	if not promise then
		promise = Promise.new(function(resolve, _)
			if #Cryo.Dictionary.keys(self.audioDevices) > 0 then
				log:trace("Found existing AudioDeviceInput")
				resolve()
			else
				self.audioDeviceInputAdded.Event:Connect(function()
					log:trace("Found new AudioDeviceInput")
					resolve()
				end)
			end
		end)
	end
	return promise
end

function CoreVoiceManager:checkAndUpdateSequence(key: string, sequenceNumber: number)
	if not sequenceNumber then
		return 0
	end

	if not self.SequenceNumbers[key] then
		self.SequenceNumbers[key] = sequenceNumber
		return 0
	end

	local difference = sequenceNumber - self.SequenceNumbers[key]
	if difference > 0 then
		self.SequenceNumbers[key] = sequenceNumber
	end

	return difference - 1
end

local function isIgnoredAudioInput(instance): boolean -- 3 equivalent calls inferred from this helper
	return instance:IsDescendantOf(CoreGui)
end

function CoreVoiceManager:_onAudioDeviceInputAdded(input)
	if FFlagExpChatDictation and isIgnoredAudioInput(input) then -- inferred equivalent call
		return
	end
	log:debug("Found new audio device instance for {}", input.Player and input.Player.Name)
	self.audioDevices[input] = self:CreateAudioDeviceData(input)
	if FFlagMicIndicatorRequiresVoiceDevice then
		self:_setLocalAudioDevice(
			input,
			if FFlagFindVoiceChatDeviceByTag then isLocalVoiceChatAudioDeviceInput(input) else input.Player == Players.LocalPlayer -- inferred equivalent call
		)
	end
	self:emit("OnAudioDeviceInputAdded")
	self:StartAnalysis(input)
end

function CoreVoiceManager:_registerVoiceConsumerWhenDeviceReady()
	local localPlayer = Players.LocalPlayer

	local audioDeviceInput
	if not localPlayer then
		audioDeviceInput = nil
	elseif FFlagFindVoiceChatDeviceByTag then
		audioDeviceInput = findLocalVoiceChatAudioDeviceInput(localPlayer) -- inferred equivalent call
	else
		audioDeviceInput = localPlayer:FindFirstChildOfClass("AudioDeviceInput")
	end
	if not audioDeviceInput and VoiceChatService.UseNewAudioApi then
		log:debug("No local AudioDeviceInput yet, registering voice consumer once it's added")
		self._voiceConsumerAwaitingDevice = true
		return
	end
	self:_registerVoiceConsumer(audioDeviceInput)
end

function CoreVoiceManager:_registerVoiceConsumerForLocalDevice(voiceConsumerDevice)
	self._voiceConsumerAwaitingDevice = false
	log:debug("Local AudioDeviceInput added, registering voice consumer")
	self:_registerVoiceConsumer(voiceConsumerDevice)
end

function CoreVoiceManager:_registerVoiceConsumer(p)
	local consumer = self.micManager:RegisterConsumer({
		id = "voice_chat",
		consumerType = "VoiceChat",
		device = p,
	})
	if FFlagMicIndicatorRequiresVoiceDevice and consumer then
		self._voiceConsumerDevice = p
	end
end

function CoreVoiceManager:_clearVoiceConsumerDevice()
	self._voiceConsumerAwaitingDevice = false
	self._voiceConsumerDevice = nil
end

function CoreVoiceManager:_setLocalAudioDevice(voiceConsumerDevice, flag: boolean)
	if flag == (self._localAudioDevices[voiceConsumerDevice] ~= nil) then
		return
	end

	if flag then
		self._localAudioDevices[voiceConsumerDevice] = true
		if self._voiceConsumerAwaitingDevice then
			self:_registerVoiceConsumerForLocalDevice(voiceConsumerDevice)
		end
	else
		self._localAudioDevices[voiceConsumerDevice] = nil
		if self._voiceConsumerDevice == voiceConsumerDevice then
			log:debug("Voice consumer's AudioDeviceInput removed, registering voice consumer once a new one is added")
			self.micManager:UnregisterConsumer("voice_chat", true)
			self._voiceConsumerDevice = nil
			self._voiceConsumerAwaitingDevice = true
		end
	end
	self:emit("OnLocalAudioDeviceChanged")
end

function CoreVoiceManager:HasLocalVoiceDevice(): boolean
	if not VoiceChatService.UseNewAudioApi then
		return true
	end
	return next(self._localAudioDevices) ~= nil
end

function CoreVoiceManager:onInstanceAdded(audioDeviceInput)
	if audioDeviceInput:IsA("AudioDeviceInput") then
		self:_onAudioDeviceInputAdded(audioDeviceInput)
	end
end

function CoreVoiceManager:GetSendMuteEvent()
	if not self.SendMuteEvent then
		self.SendMuteEvent = RobloxReplicatedStorage:WaitForChild("SetUserActive", 10)
	end
	return self.SendMuteEvent
end

function CoreVoiceManager:GetToggleVoiceChangerEvent()
	if not self.SendVoiceChangerEvent then
		self.SendVoiceChangerEvent = ReplicatedStorage:WaitForChild("ToggleUserVoiceChanger", 10)
	end
	return self.SendVoiceChangerEvent
end

function CoreVoiceManager:GetInputToModifierWire()
	if not self.InputToModifierWire then
		self.InputToModifierWire = Players.LocalPlayer:FindFirstChild("InputToModifier")
	end
	return self.InputToModifierWire
end

function CoreVoiceManager:GetPartyVoiceDeviceInput()
	if not self.PartyVoiceDeviceInput then
		self.PartyVoiceDeviceInput = Players.LocalPlayer:FindFirstChild("PartyVoiceDeviceInput")
	end
	return self.PartyVoiceDeviceInput
end

function CoreVoiceManager:GetSetVoicePackEvent()
	if not self.SetVoicePackEvent then
		self.SetVoicePackEvent = ReplicatedStorage:WaitForChild("SetVoicePack", 10)
	end
	return self.SetVoicePackEvent
end

function CoreVoiceManager:GetVoiceChangerWasToggledEvent()
	if not self.VoiceChangerWasToggledEvent then
		self.VoiceChangerWasToggledEvent = ReplicatedStorage:WaitForChild("VoiceChangerWasToggled", 3)
	end
	return self.VoiceChangerWasToggledEvent
end

local function WireUp(sourceInstance, targetInstance) -- 1 equivalent call inferred from this helper
	local wire = Instance.new("Wire")
	wire.SourceInstance = sourceInstance
	wire.TargetInstance = targetInstance
	wire.Parent = targetInstance
	return wire
end

local function GetAnalysisHost() -- 2 equivalent calls inferred from this helper
	return RobloxReplicatedStorage
end

function CoreVoiceManager:GetAnalyzer(player)
	local name = player.Name .. "_Analyzer"
	local analysisHost = GetAnalysisHost() -- inferred equivalent call
	local audioAnalyzer = analysisHost:FindFirstChild(name)
	if not audioAnalyzer then
		audioAnalyzer = Instance.new("AudioAnalyzer")
		audioAnalyzer.SpectrumEnabled = false
		audioAnalyzer.Name = name
		audioAnalyzer.Parent = analysisHost
	end
	return audioAnalyzer
end

local function toDecibels(peakLevel: number): number -- 1 equivalent call inferred from this helper
	return math.log10(peakLevel) * 20
end

function CoreVoiceManager:IsSignalActive(userId: number): boolean
	if not fFlagUseAudioAnalyzer then
		return false
	end

	local player = Players:GetPlayerByUserId(userId)
	if not player then
		return false
	end
	local peakLevel = self:GetAnalyzer(player).PeakLevel

	return toDecibels(peakLevel) > -36 -- inferred equivalent call
end

function CoreVoiceManager:StopAnalysis(object)
	if not fFlagUseAudioAnalyzer then
		return
	end

	for _, connectedWire in object:GetConnectedWires("Output") do
		local targetInstance = connectedWire.TargetInstance
		if targetInstance and targetInstance:IsDescendantOf(GetAnalysisHost()) then -- inferred equivalent call
			connectedWire:Destroy()
		end
	end
end

function CoreVoiceManager:StartAnalysis(p)
	if not fFlagUseAudioAnalyzer then
		return
	end

	self:StopAnalysis(p)

	local player = p.Player
	if not player then
		return
	end
	WireUp(p, self:GetAnalyzer(player)) -- inferred equivalent call
end

function CoreVoiceManager:GetVoiceConnectCookie()
	local success, result = pcall(function()
		return self.AppStorageService:GetItem(Constants.VOICE_CONNECT_DISCONNECT_KEY_V3)
	end)

	if success and result then
		return result
	end

	return ""
end

function CoreVoiceManager:GetVoiceConnectCookieValue(): boolean
	local success, result = pcall(function()
		return self.AppStorageService:GetItem(Constants.VOICE_CONNECT_DISCONNECT_KEY_V3)
	end)

	return not success or result == "true"
end

function CoreVoiceManager:SetVoiceConnectCookieValue(voiceConnectCookieValue: boolean)
	local success = pcall(function()
		self.AppStorageService:SetItem(Constants.VOICE_CONNECT_DISCONNECT_KEY_V3, tostring(voiceConnectCookieValue))
		self.AppStorageService:Flush()
	end)
	return success
end

function CoreVoiceManager:GetVoiceRewarmCookie()
	local success, result = pcall(function()
		return self.AppStorageService:GetItem(Constants.VOICE_REWARM_KEY)
	end)

	if success and result then
		log:debug("Got voice re-warm cookie: {}", result)
		return result
	end

	log:debug("Voice re-warm cookie not set, returning empty string")
	return ""
end

function CoreVoiceManager:SetVoiceRewarmCookie(voiceRewarmReArmCount: string)
	log:debug("Setting voice re-warm cookie to {}", voiceRewarmReArmCount)
	pcall(function()
		self.AppStorageService:SetItem(Constants.VOICE_REWARM_KEY, tostring(voiceRewarmReArmCount))
		self.AppStorageService:Flush()
	end)
end

function CoreVoiceManager:ShouldRewarmUser(): boolean
	local voiceRewarmCookie = self:GetVoiceRewarmCookie()
	if voiceRewarmCookie == "" then
		return true
	end

	local v = tonumber(voiceRewarmCookie) or 0
	return game:GetFastInt("VoiceRewarmReArmCount") > v
end

function CoreVoiceManager:ConsumeVoiceRewarm()
	self:SetVoiceRewarmCookie(tostring(game:GetFastInt("VoiceRewarmReArmCount")))
end

function CoreVoiceManager:SetNewUserFTUXCookieValue(newUserFTUXCookieValue: boolean)
	local success = pcall(function()
		self.AppStorageService:SetItem(Constants.SEAMLESS_VOICE_FTUX_KEY, tostring(newUserFTUXCookieValue))
		self.AppStorageService:Flush()
	end)
	return success
end

function CoreVoiceManager:SetAndSyncActive(state, active: boolean)
	if GetFFlagCoreMicManagerRefactor() then
		return self.micManager:SetAndSyncActive(state, active)
	end

	state.Active = active
	local sendMuteEvent = self:GetSendMuteEvent()
	if sendMuteEvent and state.Player == Players.LocalPlayer then
		sendMuteEvent:FireServer(active)
	end
end

function CoreVoiceManager:CreateAudioDeviceData(instance)
	local audioDeviceData = {}
	local isLocalPlayer = instance.Player == Players.LocalPlayer

	if enableMutedByLocalUser then
		if not instance.MutedByLocalUser then
			if self.muteAll and not isLocalPlayer then
				instance.MutedByLocalUser = true
			end
			if instance.Player and self.mutedPlayers[instance.Player.UserId] then
				instance.MutedByLocalUser = true
			end
		end
	elseif instance.Active then
		if self.muteAll and not isLocalPlayer then
			instance.Active = false
		end

		if instance.Player and self.mutedPlayers[instance.Player.UserId] then
			instance.Active = false
		end
	end

	if instance.Active and isLocalPlayer and self.localMuted == nil then
		self:SetAndSyncActive(instance, false)
	end

	local fFlagCoreMicManagerRefactor = FFlagHideMicWhileJoinVoiceShown and GetFFlagCoreMicManagerRefactor()
	if fFlagCoreMicManagerRefactor and isLocalPlayer and self.localMuted ~= nil and not self.isInCall then
		local active = self.micManager:_shouldLocalAudioDeviceBeActive()
		if instance.Active ~= active then
			log:debug("Mismatch between the mic state and device.Active")
			self:SetAndSyncActive(instance, active)
		end
	elseif
		isLocalPlayer
		and self.localMuted ~= nil
		and self.localMuted ~= not instance.Active
		and not self.isInCall
	then
		log:debug("Mismatch between LocalMuted and device.Active")
		local active = not self.localMuted
		instance.Active = active
		local sendMuteEvent = self:GetSendMuteEvent()
		if sendMuteEvent then
			sendMuteEvent:FireServer(active)
		end
	elseif self.isInCall and isLocalPlayer then
		local active = not self.callMutedState
		log:debug("Overwriting Active State to match Iris call. .Active = {}", active)
		instance.Active = active
		local sendMuteEvent = self:GetSendMuteEvent()
		if sendMuteEvent then
			sendMuteEvent:FireServer(active)
		end
	end

	audioDeviceData.onPlayerChanged = instance:GetPropertyChangedSignal("Player"):Connect(function()
		isLocalPlayer = instance.Player == Players.LocalPlayer
		if isLocalPlayer then
			if instance.Active and self.localMuted == nil then
				log:debug("Player is still in connecting state, setting Active to false")
				self:SetAndSyncActive(instance, false)
			elseif fFlagCoreMicManagerRefactor and self.localMuted ~= nil then
				local active = self.micManager:_shouldLocalAudioDeviceBeActive()
				if instance.Active ~= active then
					log:debug("Mismatch between the mic state and device.Active")
					self:SetAndSyncActive(instance, active)
				end
			elseif self.localMuted ~= nil and self.localMuted ~= not instance.Active then
				log:debug("Mismatch between LocalMuted and device.Active")
				self:SetAndSyncActive(instance, not self.localMuted)
			end
		elseif self.muteAll or instance.Player and self.mutedPlayers[instance.Player.UserId] then
			if enableMutedByLocalUser then
				instance.MutedByLocalUser = true
			else
				instance.Active = false
			end
		end

		if FFlagMicIndicatorRequiresVoiceDevice then
			self:_setLocalAudioDevice(
				instance,
				if FFlagFindVoiceChatDeviceByTag then isLocalVoiceChatAudioDeviceInput(instance) else isLocalPlayer -- inferred equivalent call
			)
		end
		self:emit("OnDevicePlayerChanged")
		self:StartAnalysis(instance)
	end)

	audioDeviceData.onMutedChanged = instance:GetPropertyChangedSignal("Muted"):Connect(function()
		self:emit("OnDeviceMuteChanged")
	end)

	if not enableMutedByLocalUser then
		audioDeviceData.onActiveChanged = instance:GetPropertyChangedSignal("Active"):Connect(function()
			self:emit("OnDeviceActiveChanged")
			if self.muteAll and not isLocalPlayer then
				instance.Active = false
			end
			if instance.Player and self.mutedPlayers[instance.Player.UserId] then
				instance.Active = false
			end
		end)
	elseif fFlagDebugShowAudioDeviceInputDebugger then
		audioDeviceData.onActiveChanged = instance:GetPropertyChangedSignal("Active"):Connect(function()
			self:emit("OnDeviceActiveChanged")
		end)
		audioDeviceData.onMutedByLocalUserChanged = instance:GetPropertyChangedSignal("MutedByLocalUser")
			:Connect(function()
				self:emit("OnDeviceMutedByLocalUserChanged")
			end)
	end

	if VoiceChatService.UseNewAudioApi then
		audioDeviceData.onActiveChangedDisconnectGuard = instance:GetPropertyChangedSignal("Active"):Connect(function()
			if instance.Active and instance.Player == Players.LocalPlayer and self.localMuted == nil then
				self:SetAndSyncActive(instance, false)
			end
		end)
	end

	return audioDeviceData
end

function CoreVoiceManager:onInstanceRemove(audioDeviceInput)
	if audioDeviceInput:IsA("AudioDeviceInput") then
		if FFlagExpChatDictation and isIgnoredAudioInput(audioDeviceInput) then -- inferred equivalent call
			return
		end

		self:StopAnalysis(audioDeviceInput)
		log:trace(
			"Removing AudioDeviceInput {} {} {}",
			audioDeviceInput,
			"for user",
			audioDeviceInput.Player and audioDeviceInput.Player.UserId
		)
		local audioDevice = self.audioDevices[audioDeviceInput]
		if audioDevice then
			if not enableMutedByLocalUser then
				audioDevice.onActiveChanged:Disconnect()
			elseif fFlagDebugShowAudioDeviceInputDebugger then
				if audioDevice.onActiveChanged then
					audioDevice.onActiveChanged:Disconnect()
				end
				if audioDevice.onMutedByLocalUserChanged then
					audioDevice.onMutedByLocalUserChanged:Disconnect()
				end
			end
			audioDevice.onMutedChanged:Disconnect()
			audioDevice.onPlayerChanged:Disconnect()
			if audioDevice.onActiveChangedDisconnectGuard then
				audioDevice.onActiveChangedDisconnectGuard:Disconnect()
			end
		end
		self.audioDevices[audioDeviceInput] = nil
		if FFlagMicIndicatorRequiresVoiceDevice then
			self:_setLocalAudioDevice(audioDeviceInput, false)
		end
		self:emit("OnAudioDeviceInputRemoved")
		if fFlagUseAudioAnalyzer and audioDeviceInput.Player then
			self:GetAnalyzer(audioDeviceInput.Player):Destroy()
		end
	end
end

function CoreVoiceManager:hookupAudioDeviceInputListener()
	log:debug("Hooking up audio device listeners")
	local localPlayer = Players.LocalPlayer
	if FFlagUseAudioDeviceInputAddedSignal then
		SoundService.AudioDeviceInputAdded:Connect(function(p)
			self:_onAudioDeviceInputAdded(p)
		end)
	else
		SoundService.AudioInstanceAdded:Connect(function(audioDeviceInput)
			self:onInstanceAdded(audioDeviceInput)
		end)
	end

	local audioDeviceInput = localPlayer:FindFirstChildOfClass("AudioDeviceInput")
	log:debug("Found local user audio device {}", audioDeviceInput)
	if audioDeviceInput then
		self:onInstanceAdded(audioDeviceInput)
	end
	if VoiceChatService.EnableDefaultVoice then
		log:debug("Creating default voice listener")
		if not game:GetEngineFeature("SoundServiceControlsDefaultListenerLocation") then
			local audioListener = Instance.new("AudioListener")

			audioListener.Parent = workspace.CurrentCamera
			local wire = Instance.new("Wire")
			wire.Parent = audioListener
			local audioDeviceOutput = Instance.new("AudioDeviceOutput")
			audioDeviceOutput.Parent = wire
			wire.SourceInstance = audioListener
			wire.TargetInstance = audioDeviceOutput
		end

		for _, rbxDefaultVoiceEmitter in CollectionService:GetTagged("RbxDefaultVoiceEmitter") do
			Utils.destroyDefaultEmitter(rbxDefaultVoiceEmitter)
		end
		CollectionService:GetInstanceAddedSignal("RbxDefaultVoiceEmitter"):Connect(Utils.destroyDefaultEmitter)

		localPlayer.CharacterAdded:Connect(Utils.avoidEmitting)
		if localPlayer.Character then
			Utils.avoidEmitting(localPlayer.Character)
		end
	end

	game.DescendantRemoving:Connect(function(descendant)
		self:onInstanceRemove(descendant)
	end)

	for _, descendant in game:GetDescendants() do
		self:onInstanceAdded(descendant)
	end

	Players.PlayerRemoving:Connect(function(player)
		for k in self.audioDevices do
			if k.Player and k.Player == player then
				self:onInstanceRemove(k)
			end
		end
	end)
end

function CoreVoiceManager:RejoinCurrentChannel()
	pcall(function()
		local groupId = self.service:GetGroupId()
		if groupId and groupId ~= "" then
			local isPublishPaused = self.service:IsPublishPaused()
			self.service:Leave()
			log:debug("Rejoining current channel {}", groupId)
			self.participants = {}
			self.participantsUpdate:Fire(self.participants)
			local joined = self.service:JoinByGroupIdToken(groupId, isPublishPaused, true)
			if not joined then
				self:emit("OnInitialJoinFailed")
			end
		end
	end)
end

function CoreVoiceManager:RejoinChannel(kind: string?, p)
	log:debug("Rejoining previous channel {} with mute status {}", kind, p)

	if kind and kind ~= "" then
		pcall(function()
			self.service:Leave()
			self.participants = {}
			self.participantsUpdate:Fire(self.participants)
			local joined = self.service:JoinByGroupIdToken(kind, p, true)
			if not joined then
				self:emit("OnInitialJoinFailed")
			end
		end)
	end
end

function CoreVoiceManager:RejoinVoice()
	if GetFFlagVoiceChatClientRewriteMasterLua() then
		log:debug("Rejoining voice")

		self.participants = {}
		self.participantsUpdate:Fire(self.participants)
		VoiceChatService:rejoinVoice()
	end
end

function CoreVoiceManager:watchSignalR()
	self.signalRConnection = self.NotificationService.RobloxEventReceived:Connect(function(p)
		local namespace = p.namespace
		if not WATCHED_NAMESPACES[namespace] then
			return
		end

		local jsonDecode = Utils.jsonDecode(p.detail)

		local signalREvent = self.SignalREventTable[jsonDecode.type]
		if signalREvent then
			signalREvent:Fire(jsonDecode)
		end
		local sequenceNumber = jsonDecode.SequenceNumber
		log:trace("SignalR message {}: {}", namespace, sequenceNumber)

		local result = self:checkAndUpdateSequence(namespace, sequenceNumber)
		if result > 0 then
			self.Analytics:reportReconnectDueToMissedSequence()
		elseif result < -1 then
			self.Analytics:reportOutOfOrderSequence()
		end
	end)

	self.signalRConnectionChanged = self.NotificationService.RobloxConnectionChanged:Connect(
		function(kind, connectionState, _, p)
			if kind == "signalR" then
				if connectionState ~= Enum.ConnectionState.Connected then
					log:info("SignalR disconnected")
					return
				end

				for k, sequenceNumber in pairs(Utils.jsonDecode(p)) do
					if not WATCHED_NAMESPACES[k] then
						continue
					end
					log:trace("SignalR message {}: {}", k, sequenceNumber)

					local result = self:checkAndUpdateSequence(k, sequenceNumber)
					if result > 0 then
						self.Analytics:reportReconnectDueToMissedSequence()
					elseif result < -1 then
						self.Analytics:reportOutOfOrderSequence()
					end
				end
			end
		end
	)
end

function CoreVoiceManager:StopSignalRConnection()
	if self.signalRConnectionChanged then
		self.signalRConnectionChanged:Disconnect()
		self.signalRConnectionChanged = nil
	end
	if self.signalRConnection then
		self.signalRConnection:Disconnect()
		self.signalRConnection = nil
	end
end

function CoreVoiceManager:getService()
	return self.service
end

function CoreVoiceManager:ToggleMic(context: string?)
	self:ensureInitialized("toggle mic")
	if GetFFlagCoreMicManagerRefactor() then
		return self.micManager:SetMicActive(self.micManager.localMuted, context)
	end
	if self.localMuted == nil then
		log:trace("ToggleMic context: {} - Voice not connected yet", context)
		return
	end

	log:trace("ToggleMic context: {}", context)

	if GetFFlagJoinWithoutMicPermissions() then
		if self.permissionState == PERMISSION_STATE.PENDING_MIC then
			log:debug("In pending mic mode, requesting permission")
			local function fn(p)
				if p.hasMicPermissions then
					self.permissionState = PERMISSION_STATE.LISTEN_AND_TALK
				else
					self.permissionState = PERMISSION_STATE.LISTEN_ONLY
				end
				log:debug("Got permissions, setting state to {}", self.permissionState)
				self:ToggleMic(context)
			end
			self:emit("GetPermissions", fn, { PermissionsProtocol.Permissions.MICROPHONE_ACCESS }, false)
			return
		elseif self.permissionState == PERMISSION_STATE.LISTEN_ONLY then
			log:debug("User tried to unmute despite being in listen only mode")
			self:emit("OnPermissionRequested")
			return
		end
	end

	if self.isPlayerWatchingAd then
		log:trace("User is watching an ad, skipping toggling mic")
		return
	end

	if VoiceChatService.UseNewAudioApi then
		self.localMuted = not self.localMuted
		local active = not self.localMuted
		log:trace("Setting self mute to {} context: {}", active, context)
		local sendMuteEvent = self:GetSendMuteEvent()
		if sendMuteEvent then
			sendMuteEvent:FireServer(active)
			for k in self.audioDevices do
				if k.Player and k.Player == Players.LocalPlayer then
					k.Active = active
				end
			end
			self.muteChanged:Fire(self.localMuted)
		else
			log:error("Could not find SendMuteEvent")
		end
	else
		local localMuted = not self.service:IsPublishPaused()
		log:trace("Setting self mute to {} context: {}", localMuted, context)

		self.service:PublishPause(localMuted)
		self.localMuted = localMuted
		self.muteChanged:Fire(localMuted)
	end

	if not self.localMuted then
		self.talkingChanged:Fire(self.isTalking)
		self:emit("OnShowDataConsentToast")
	end

	if context then
		self.Analytics:reportVoiceMuteSelf((self:JoinWithVoiceMuteData({
			context = context,
			muted = self.localMuted,
		})))
	end
end

function CoreVoiceManager:ToggleVoiceChanger(_: string?)
	self:ensureInitialized("toggle voice changer")
	if self.localMuted == nil then
		return
	end

	if VoiceChatService.UseNewAudioApi then
		self.isVoiceChangerActive = not self.isVoiceChangerActive
		log:trace("setting voice changer active to {}", self.isVoiceChangerActive)
		local toggleVoiceChangerEvent = self:GetToggleVoiceChangerEvent()
		if toggleVoiceChangerEvent then
			toggleVoiceChangerEvent:FireServer(self.isVoiceChangerActive)
			self.voiceChangerChanged:Fire(self.isVoiceChangerActive)
		else
			log:error("Could not find ToggleVoiceChangerEvent")
		end
	else
		self.isVoiceChangerActive = false
		log:trace("forcibly disabling voice changer since using old audio api", self.isVoiceChangerActive)
		local toggleVoiceChangerEvent = self:GetToggleVoiceChangerEvent()
		if toggleVoiceChangerEvent then
			toggleVoiceChangerEvent:FireServer(self.isVoiceChangerActive)
			self.voiceChangerChanged:Fire(self.isVoiceChangerActive)
		else
			log:error("Could not find ToggleVoiceChangerEvent")
		end
	end
end

function CoreVoiceManager:ToggleVoiceChangerHearMyself(_: string?)
	if self.localMuted == nil then
		return
	end

	if VoiceChatService.UseNewAudioApi then
		self.isVoiceChangerHearMyselfActive = not self.isVoiceChangerHearMyselfActive
		local inputToModifierWire = self:GetInputToModifierWire()
		local partyVoiceDeviceInput = self:GetPartyVoiceDeviceInput()

		if inputToModifierWire and partyVoiceDeviceInput then
			log:trace("setting voice changer hear myself active to {}", self.isVoiceChangerHearMyselfActive)
			if self.isVoiceChangerHearMyselfActive then
				inputToModifierWire.SourceInstance = partyVoiceDeviceInput
			else
				inputToModifierWire.SourceInstance = nil
			end
			self.voiceChangerHearMyselfChanged:Fire(self.isVoiceChangerHearMyselfActive)
		else
			log:error("Could not find InputToModifierWire or PartyVoiceDeviceInput")
		end
	end
end

function CoreVoiceManager:SetVoicePack(currentVoicePack: string)
	self:ensureInitialized("set voice pack")
	if self.localMuted == nil then
		return
	end

	if VoiceChatService.UseNewAudioApi then
		self.currentVoicePack = currentVoicePack
		log:trace("setting current voice pack to {}", self.currentVoicePack)
		local setVoicePackEvent = self:GetSetVoicePackEvent()
		if setVoicePackEvent then
			setVoicePackEvent:FireServer("VoicePack_" .. self.currentVoicePack)
		else
			log:error("Could not find SetVoicePackEvent")
		end
	end
end

function CoreVoiceManager:JoinWithVoiceMuteData(p)
	local localPlayer = Players.LocalPlayer
	return Cryo.Dictionary.join({
		userId = localPlayer.UserId,
		clientSessionId = self:GetSessionId(),
		channelId = self:GetChannelId(),
	}, p)
end

function CoreVoiceManager:_reportJoinFailed(p, err)
	self.Analytics:reportVoiceChatJoinResult(false, p, err)
	self:emit("OnReportJoinFailed", p)
end

function CoreVoiceManager:_registerVoiceChatConsumerOnJoined(newState)
	if
		not GetFFlagMicConsumerRegistry()
		or not GetFFlagCoreMicManagerRefactor()
		or newState ~= Enum.VoiceChatState.Joined
	then
		return
	end

	if FFlagMicIndicatorRequiresVoiceDevice then
		self:_registerVoiceConsumerWhenDeviceReady()
		return
	end
	local localPlayer = Players.LocalPlayer
	self.micManager:RegisterConsumer({
		id = "voice_chat",
		consumerType = "VoiceChat",
		device = if not localPlayer then nil
			elseif FFlagFindVoiceChatDeviceByTag then findLocalVoiceChatAudioDeviceInput(localPlayer) -- inferred equivalent call
			else localPlayer:FindFirstChildOfClass("AudioDeviceInput"),
	})
end

function CoreVoiceManager:_applyVoiceRejoinMicState(newState, flag: boolean, localMuted: boolean)
	if self.localMuted ~= nil then
		self._mutedBeforeRejoin = self.localMuted
	end

	if newState == Enum.VoiceChatState.JoiningRetry then
		flag = true
	end

	if flag then
		self.localMuted = nil
		self:_syncLocalAudioDeviceActive()
		return flag, localMuted
	end

	if newState ~= Enum.VoiceChatState.Joined then
		return flag, localMuted
	end

	local mutedBeforeRejoin = self._mutedBeforeRejoin == true
	self._mutedBeforeRejoin = nil
	if mutedBeforeRejoin and localMuted == false and GetFFlagCoreMicManagerRefactor() then
		if not VoiceChatService.UseNewAudioApi then
			self.service:PublishPause(true)
		end
		self.localMuted = true
		self.muteChanged:Fire(true)
		self:_syncLocalAudioDeviceActive()
		return flag, true
	end

	return flag, localMuted
end

function CoreVoiceManager:_syncLocalAudioDeviceActive()
	if GetFFlagCoreMicManagerRefactor() then
		return self.micManager:SyncLocalAudioDeviceActive()
	end
	if not VoiceChatService.UseNewAudioApi then
		return
	end
	local active = self.localMuted ~= nil and not self.localMuted
	for k in self.audioDevices do
		if k.Player and k.Player == Players.LocalPlayer then
			k.Active = active
		end
	end
end

function CoreVoiceManager:_setupEarlyAudioDeviceGuard()
	if GetFFlagCoreMicManagerRefactor() then
		return self.micManager:SetupEarlyAudioDeviceGuard()
	end
	local function shouldDeactivate(instance) -- 3 equivalent calls inferred from this helper
		return VoiceChatService.UseNewAudioApi
			and not (FFlagExpChatDictation and isIgnoredAudioInput(instance)) -- inferred equivalent call
			and instance.Player == Players.LocalPlayer
			and instance.Active
			and self.localMuted == nil
	end

	local function guardDevice(instance)
		if shouldDeactivate(instance) then -- inferred equivalent call
			instance.Active = false
		end

		instance:GetPropertyChangedSignal("Player"):Connect(function()
			if shouldDeactivate(instance) then -- inferred equivalent call
				instance.Active = false
			end
		end)

		instance:GetPropertyChangedSignal("Active"):Connect(function()
			if shouldDeactivate(instance) then -- inferred equivalent call
				instance.Active = false
			end
		end)
	end

	if FFlagUseAudioDeviceInputAddedSignal then
		SoundService.AudioDeviceInputAdded:Connect(function(instance)
			guardDevice(instance)
		end)
	else
		SoundService.AudioInstanceAdded:Connect(function(audioDeviceInput)
			if audioDeviceInput:IsA("AudioDeviceInput") then
				guardDevice(audioDeviceInput)
			end
		end)
	end

	for _, audioDeviceInput in game:GetDescendants() do
		if audioDeviceInput:IsA("AudioDeviceInput") then
			guardDevice(audioDeviceInput)
		end
	end
end

function CoreVoiceManager:_waitForAdToStopPlaying(Players)
	if not Players:IsAdPlaying() then
		return Promise.resolve()
	end

	log:debug("Holding the voice join until the ad is done playing")
	return Promise.new(function(resolve, _, onCancel)
		local adPlayingChangedConnection
		adPlayingChangedConnection = Players.AdPlayingChanged:Connect(function(flag: boolean)
			if not flag then
				adPlayingChangedConnection:Disconnect()
				resolve()
			end
		end)
		onCancel(function()
			adPlayingChangedConnection:Disconnect()
		end)
	end)
end

function CoreVoiceManager:_asyncInit()
	self:CheckCallState()
	self:_setupEarlyAudioDeviceGuard()

	local canUseServiceAsync = self:canUseServiceAsync()
	if FFlagVoiceDeferJoinWhileAdPlaying then
		canUseServiceAsync = canUseServiceAsync:andThen(function(p)
			return self:_waitForAdToStopPlaying(Players):andThen(function()
				return p
			end)
		end)
	end

	return canUseServiceAsync:andThen(function(_)
		local serviceName = "VoiceChatService"
		if game:GetEngineFeature("UseNewVoiceChatService") then
			serviceName = "VoiceChatInternal"
			log:debug("Using VoiceChatInternal")
		end
		local success, result = pcall(function()
			local service = game:GetService(serviceName)
			if
				service
				and (
					service:GetVoiceChatApiVersion() < MIN_VOICE_CHAT_API_VERSION_IS_CONTEXT_ENABLED
					or service:IsContextVoiceEnabled()
				)
			then
				self.voiceEnabled = true
				self.service = service

				self:SetupParticipantListeners()
			end
		end)

		if GetFFlagVoiceChatClientRewriteMasterLua() then
			VoiceChatService:joinVoice()
			log:debug("Starting Voice Chat Client Join Operation")
		else
			local VoiceChatService2 = game:GetService("VoiceChatService")
			if VoiceChatService2 then
				VoiceChatService2:joinVoice()
				log:debug("Starting Voice Chat Client Join Operation")
			end
		end

		if not success then
			log:warning("EnableVoiceChat flag is enabled but GetService panicked {}", result)
			self:_reportJoinFailed("getServiceFailed", Analytics.ERROR)
			if self.options.passInitErrorInPromiseReject then
				return Promise.reject({ code = "INIT_ERROR_GET_SERVICE_FAILED" })
			end
			return Promise.reject()
		elseif not self.service then
			log:debug("VoiceChatService is not set after init")
			self:_reportJoinFailed("contextNotEnabled")
			if self.options.passInitErrorInPromiseReject then
				return Promise.reject({ code = "INIT_ERROR_CONTEXT_NOT_ENABLED" })
			end
			return Promise.reject()
		end
		self:emit("OnVoiceChatServiceInitialized")
		self:watchSignalR()
		return Promise.resolve()
	end)
end

function CoreVoiceManager:UpdateLocalMetering()
	if GetFFlagCoreMicManagerRefactor() then
		return self.micManager:UpdateLocalMetering()
	end
	self.isTalking = self:IsSignalActive(Players.LocalPlayer.UserId)
	if self.localMuted == false then
		self.talkingChanged:Fire(self.isTalking)
	end
end

function CoreVoiceManager:asyncInit()
	if self.service then
		log:trace("Manager already initialized")
		return Promise.resolve()
	end

	if not self.initPromise then
		self.initPromise = self:_asyncInit()

		if self.AdService then
			local function setupRewardedAdMuting(object)
				local localMuted = false
				object.AdService.RewardedVideoAdStarted:Connect(function()
					if object.localMuted == nil then
						return
					end

					localMuted = object.localMuted

					if not object.localMuted then
						object:ToggleMic(Constants.REWARDED_VIDEO_AD_STARTED)
					end

					object.isPlayerWatchingAd = true
					if GetFFlagCoreMicManagerRefactor() then
						object.micManager:SetAdMuteBlocked(true)
					end
				end)

				object.AdService.RewardedVideoAdEnded:Connect(function()
					if object.localMuted == nil then
						return
					end

					object.isPlayerWatchingAd = false
					if GetFFlagCoreMicManagerRefactor() then
						object.micManager:SetAdMuteBlocked(false)
					end

					if localMuted ~= object.localMuted then
						object:ToggleMic(Constants.REWARDED_VIDEO_AD_ENDED)
					end
				end)
			end

			setupRewardedAdMuting(self)
		end

		if FFlagEnablePartyVoiceChangersInLua and not self.voiceChangerWasToggledEvent then
			task.spawn(function()
				local voiceChangerWasToggledEvent = self:GetVoiceChangerWasToggledEvent()
				if voiceChangerWasToggledEvent then
					voiceChangerWasToggledEvent.OnClientEvent:Connect(
						function(key: number, isVoiceChangerActive: boolean)
							local participant
							if defineFastFlag then
								participant = self.participants[tostring(key)]
							else
								participant = self.participants[key]
							end

							if participant then
								participant.isVoiceChangerActive = isVoiceChangerActive
								self.voiceChangerActivePlayers[key] = isVoiceChangerActive
								self.participantsUpdate:Fire(self.participants)
							end
						end
					)
				end
			end)
		end
	end

	return self.initPromise
end

function CoreVoiceManager:IsInitialized(): boolean
	return if self.service then true else false
end

function CoreVoiceManager:ensureInitialized(p)
	if not self.service then
		error("[corescripts VCS Manager] " .. "Attempting to " .. p .. " before calling init")
	end
end

function CoreVoiceManager:GetSessionId()
	self:ensureInitialized("get session id")
	return self.service:GetSessionId()
end

function CoreVoiceManager:GetChannelId()
	self:ensureInitialized("get channel id")
	return self.service:GetChannelId()
end

function CoreVoiceManager:Disconnect()
	if FFlagFaeEnablesVoiceDevice and self._userAudioEnabledConnection then
		self._userAudioEnabledConnection:Disconnect()
		self._userAudioEnabledConnection = nil
	end
	if FFlagMicIndicatorRequiresVoiceDevice then
		self:_clearVoiceConsumerDevice()
	end
	if GetFFlagCoreMicManagerRefactor() then
		if GetFFlagMicConsumerRegistry() then
			self.micManager:UnregisterConsumer("voice_chat")
		end
		self.micManager:Disconnect()
	end
	if self.participantConnection then
		self.participantConnection:Disconnect()
		self.participantConnection = nil
	end
	if self.stateConnection then
		self.stateConnection:Disconnect()
		self.stateConnection = nil
	end
	if self.micConnection then
		self.micConnection:Disconnect()
		self.micConnection = nil
	end
	if self.blockConnection then
		self.blockConnection:Disconnect()
		self.blockConnection = nil
	end

	if self.playerModeratedConnection then
		self.playerModeratedConnection:Disconnect()
		self.playerModeratedConnection = nil
	end

	if self.voiceToxicityModalConnection then
		self.voiceToxicityModalConnection:Disconnect()
		self.voiceToxicityModalConnection = nil
	end

	if self.VoiceToxicityToastConnection then
		self.VoiceToxicityToastConnection:Disconnect()
		self.VoiceToxicityToastConnection = nil
	end

	if self.voiceReverseNudgeConnection then
		self.voiceReverseNudgeConnection:Disconnect()
		self.voiceReverseNudgeConnection = nil
	end

	if self.tempSetMicMutedToggleMicConnection then
		self.tempSetMicMutedToggleMicConnection:Disconnect()
		self.tempSetMicMutedToggleMicConnection = nil
	end

	if fFlagEnableVoiceChatMute and self.videoCaptureInProgressConnection then
		self.videoCaptureInProgressConnection:Disconnect()
		self.videoCaptureInProgressConnection = nil
	end
end

function CoreVoiceManager.RequestHidePublicVoiceUI(p)
	task.defer(function()
		p.setVoiceUIVisibility:Fire(false)
	end)
end

function CoreVoiceManager.RequestShowPublicVoiceUI(p)
	task.defer(function()
		p.setVoiceUIVisibility:Fire(true)
	end)
end

CoreVoiceManager.default = CoreVoiceManager.new(
	BlockingUtility:GetAfterBlockedStatusChangedEvent(),
	PermissionsProtocol.default,
	HttpRbxApiService,
	nil,
	nil,
	nil,
	nil,
	nil,
	ThirdPartyUserService,
	nil,
	AdService
)

if
	fFlagVoiceVolumeControlsEnableVoiceVolumeImpressionsTelemetry
	and voiceVolumeControlsApplyGameSettingsVoiceVolume
then
	local localPlayer = Players.LocalPlayer
	if localPlayer then
		localPlayer.AncestryChanged:Connect(function(_, parent)
			if parent == nil then
				CoreVoiceManager.default:ReportVoiceVolumeImpressionsIfNeeded()
			end
		end)
	end
end

return CoreVoiceManager