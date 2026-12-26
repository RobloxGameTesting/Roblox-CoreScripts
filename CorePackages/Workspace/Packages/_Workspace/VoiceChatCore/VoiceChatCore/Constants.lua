local ContentProvider = game:GetService("ContentProvider")

local v = {
	PlaceNotAvailable = -1,
	UserNotAvailable = 0,
	Checking = 1,
	Available = 2,
}

local v2 = {
	VoiceNotifications = true,
	VoiceModeration = true,
}

local list = {
	"ParticipantModeratedFromVoice",
	"VoiceToxicityModal",
	"VoiceToxicityToast",
	"VoiceReverseNudgeIconColorChange",
}

local v3 = {
	IDLE = "Idle",
	VOICE_DISABLED = "Voice Disabled",
	LISTEN_AND_TALK = "Listen and Talk",
	LISTEN_ONLY = "Listen Only",
	PENDING_MIC = "Pending Mic",
}

local v4 = {
	Idle = "Idle",
	Joining = "Joining",
	Suspended = "Suspended",
	Joined = "Joined",
	Left = "Left",
}

local v5 = {
	ALL = "all",
	FRIENDS = "friends",
	NONFRIENDS = "nonfriends",
}

local function parseBaseUrlInformation()
	local baseUrl = ContentProvider.BaseUrl

	if baseUrl:sub(#baseUrl) ~= "/" then
		baseUrl ..= "/"
	end

	local _, finish = baseUrl:find("://")

	local start, finish2 = baseUrl:find("%.", finish + 1)
	local text = baseUrl:sub(finish + 1, start - 1)

	local baseUrlText = baseUrl:sub(finish2 + 1)

	return baseUrl, text, baseUrlText
end

local _, _, text = parseBaseUrlInformation()

local text2 = string.format("https://voice.%s", text)

local text3 = string.format("https://apis.%supsellcard", text)

return {
	MIN_VOICE_CHAT_API_VERSION = 3,
	VOICE_CHAT_AUDIO_DEVICE_INPUT_TAG = "RbxDefaultVoiceDevice",
	VOICE_JOIN_PROGRESS = v4,
	MIN_VOICE_CHAT_API_VERSION_LOCAL_MIC_ACTIVITY = 9,
	MIN_VOICE_CHAT_API_VERSION_IS_CONTEXT_ENABLED = 10,
	VOICE_CHAT_AVAILABILITY = v,
	WATCHED_NAMESPACES = v2,
	VOICE_GROUP_TYPE = v5,
	WATCHED_MESSAGE_TYPES = list,
	PERMISSION_STATE = v3,
	VOICE_URL = text2,
	UPSELL_CARD_URL = text3,
	IN_EXP_UPSELL_VARIANT = {
		CONTROL = "control",
		VARIANT1 = "variant1",
		VARIANT2 = "variant2",
		VARIANT3 = "variant3",
	},
	IN_EXP_PHONE_UPSELL_IXP_LAYER = "InExperience.UpsellCard",
	EXIT_CONFIRMATION_PHONE_UPSELL_IXP_LAYER = "ExitConfirmation.UpsellCard",

	PHONE_UPSELL_VOICE_CHAT_PROP = { None = 0, VoiceChat = 1, AccountSecurity = 2 },
	VOICE_CONNECT_DISCONNECT_KEY_V2 = "SeamlessConnectToVoice",
	VOICE_CONNECT_DISCONNECT_KEY_V3 = "ConnectToVoice",
	SEAMLESS_VOICE_FTUX_KEY = "SeamlessVoiceFTUX",
	VOICE_REWARM_KEY = "VoiceRewarmOffered",

	SeamlessVoiceStatus = {
		Invalid = 0,
		Disabled = 1,
		EnabledExistingUser = 2,
		EnabledNewUser = 3,
	},

	SeamlessVoiceVariants = {
		Control = "Control",
		OnlyConnectDisconnect = "V2-Variant-1",
		HearingWithoutMicPermissions = "V2-Variant-2",
	},

	SeamlessVoiceFeatures = {
		Control = "Control",
		ConnectDisconnect = "ConnectDisconnect",
		HearingWithoutMicPermissions = "HearingWithoutMicPermissions",
		JoinVoiceIsMutedMic = "JoinVoiceIsMutedMic",
		JoinVoiceTooltip = "JoinVoiceTooltip",
		InitialJoinVoice = "InitialJoinVoice",
		DeferConnection = "DeferConnection",
		HideJoinToastSubtitle = "HideJoinToastSubtitle",
	},
	REWARDED_VIDEO_AD_STARTED = "RewardedVideoAdStarted",
	REWARDED_VIDEO_AD_ENDED = "RewardedVideoAdEnded",
	FAE_ENABLED = "Enabled",
	FAE_SETTINGS_TOAST = "SettingsToast",
}