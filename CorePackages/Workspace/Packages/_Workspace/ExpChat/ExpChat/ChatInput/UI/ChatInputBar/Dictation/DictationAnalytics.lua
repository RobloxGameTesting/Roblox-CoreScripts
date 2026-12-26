local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local TelemetryService = game:GetService("TelemetryService")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local ExpChatShared = require(parent.ExpChatShared)

local Analytics = ExpChatShared.Analytics

local rbxAnalyticsServiceExposePlaySessionId = game:GetEngineFeature("RbxAnalyticsServiceExposePlaySessionId")

local events = {
	MicClick = "dictation_mic_click",
	PermissionPrompt = "dictation_permission_prompt",
	RecordingStart = "dictation_recording_start",
	RecordingStop = "dictation_recording_stop",
	VadStop = "dictation_vad_stop",
	TranscriptionDone = "transcription_done",
	TextEdit = "text_edit",
	MessageSent = "dictation_message_sent",
	FtuxShown = "dictation_ftux_shown",
	FtuxDismiss = "dictation_ftux_dismiss",
	MicToastShown = "dictation_mic_toast_shown",
	MicToastActivated = "dictation_mic_toast_activated",
	MicToastDismiss = "dictation_mic_toast_dismiss",
	SafetyReminderTriggered = "dictation_safety_reminder_triggered",
}

local properties = {
	SttMode = "stt_mode",
	SttOutcome = "stt_outcome",
	EntryPoint = "entry_point",
	TriggerType = "trigger_type",
	Status = "status",
	Timestamp = "client_timestamp",
	PlaySessionId = "play_session_id",
	Success = "success",
	ErrorReason = "error_reason",
	LatencyMs = "latency_ms",
	CharCount = "char_count",
	FinalCharCount = "final_char_count",
	DurationSeconds = "duration_seconds",
	EditType = "edit_type",
	WasEdited = "was_edited",
	EditDistance = "edit_distance",
	TextStt = "text_stt",
	TextSent = "text_sent",
	TextSttTruncated = "text_stt_truncated",
	TextSentTruncated = "text_sent_truncated",
	DismissReason = "dismiss_reason",
	CanDeepLink = "can_deep_link",
}

local modes = {
	Standard = "standard",
	Continuous = "continuous",
}

local entryPoints = {
	Tap = "tap",
	LongPress = "long_press",
}

local triggerTypes = {
	UserManual = "user_manual",
	TimeUp = "time_up",
	AutoPause = "auto_pause",
	AutoChunk = "auto_chunk",
	SafetyIntervention = "safety_intervention",
	RateLimited = "rate_limited",
}

local permissionStatuses = {
	Granted = "granted",
	Denied = "denied",
	AlreadyAllowed = "already_allowed",
}

local editTypes = {
	Addition = "addition",
	Deletion = "deletion",
	FullClear = "full_clear",
	Mixed = "mixed",
}

local outcomes = {
	Full = "stt_full",
	Partial = "stt_partial",
}

local dismissReasons = {
	Visibility = "visibility",
	UserInteraction = "user_interaction",
}

local function getPlaySessionId() -- 1 equivalent call inferred from this helper
	if rbxAnalyticsServiceExposePlaySessionId then
		return RbxAnalyticsService:GetPlaySessionId()
	end
	return ""
end

local function fire(p, p2)
	local clone = if p2 then table.clone(p2) else {}
	clone[properties.PlaySessionId] = getPlaySessionId() -- inferred equivalent call
	if clone[properties.Timestamp] == nil then
		clone[properties.Timestamp] = os.clock()
	end
	Analytics.FireClientAnalyticsWithEventName(p, clone)
end

local counters = {
	Started = {
		eventName = "ExpChatDictationStarted",
		backends = { "RobloxTelemetryCounter" },
		lastUpdated = { 2026, 9, 9 },
		description = "A user initiated a dictation session from the chat input mic. customFields: mode (standard/continuous), entry_point (tap/long_press).",
		links = "",
	},
	Ended = {
		eventName = "ExpChatDictationEnded",
		backends = { "RobloxTelemetryCounter" },
		lastUpdated = { 2026, 11, 2 },
		description = "A dictation recording session ended. Session-level only; continuous auto-chunk stops are excluded. customFields: mode, reason (user_manual/time_up/auto_pause/safety_intervention/rate_limited).",
		links = "",
	},
	VadStop = {
		eventName = "ExpChatDictationVadStop",
		backends = { "RobloxTelemetryCounter" },
		lastUpdated = { 2026, 9, 10 },
		description = "A standard-mode dictation recording ended early because the engine VAD finalized the utterance (end-of-speech detected) rather than the user tapping stop or the timer running out. customFields: mode.",
		links = "",
	},
	Permission = {
		eventName = "ExpChatDictationPermission",
		backends = { "RobloxTelemetryCounter" },
		lastUpdated = { 2026, 9, 9 },
		description = "Microphone permission resolved for a dictation attempt. customFields: mode, result (granted/denied/already_allowed).",
		links = "",
	},
	Transcription = {
		eventName = "ExpChatDictationTranscription",
		backends = { "RobloxTelemetryCounter" },
		lastUpdated = { 2026, 9, 9 },
		description = "A speech-to-text transcription completed for a dictation utterance. customFields: mode, result (success/failure).",
		links = "",
	},
	SafetyReminder = {
		eventName = "ExpChatDictationSafetyReminder",
		backends = { "RobloxTelemetryCounter" },
		lastUpdated = { 2026, 9, 30 },
		description = 'A continuous-dictation message came back fully text-filtered and the once-per-session "use kind words" reminder was requested.',
		links = "",
	},
	MessageSent = {
		eventName = "ExpChatDictationMessageSent",
		backends = { "RobloxTelemetryCounter" },
		lastUpdated = { 2026, 9, 9 },
		description = "A chat message produced via dictation was sent. customFields: mode.",
		links = "",
	},
}

local v = TelemetryService

local function withTelemetryService(p)
	v = p or TelemetryService
end

local function logDictationCounter(p, customFields) -- 7 equivalent calls inferred from this helper
	if v then
		v:LogCounter(p, { customFields = customFields }, 1)
	end
end

local function reportStartedCounter(mode, entry_point)
	logDictationCounter(counters.Started, { mode = mode, entry_point = entry_point }) -- inferred equivalent call
end

local function reportEndedCounter(mode, reason)
	logDictationCounter(counters.Ended, { mode = mode, reason = reason }) -- inferred equivalent call
end

local function reportVadStopCounter(mode)
	logDictationCounter(counters.VadStop, { mode = mode }) -- inferred equivalent call
end

local function reportPermissionCounter(mode, result)
	logDictationCounter(counters.Permission, { mode = mode, result = result }) -- inferred equivalent call
end

local function reportTranscriptionCounter(mode, flag: boolean)
	logDictationCounter(counters.Transcription, { -- inferred equivalent call
		mode = mode or "unknown",
		result = flag and "success" or "failure",
	})
end

local function reportMessageSentCounter(mode)
	logDictationCounter(counters.MessageSent, { mode = mode }) -- inferred equivalent call
end

local function reportSafetyReminderCounter()
	logDictationCounter(counters.SafetyReminder, {}) -- inferred equivalent call
end

return {
	Events = events,
	Properties = properties,
	Modes = modes,
	EntryPoints = entryPoints,
	TriggerTypes = triggerTypes,
	PermissionStatuses = permissionStatuses,
	EditTypes = editTypes,
	Outcomes = outcomes,
	DismissReasons = dismissReasons,
	Counters = counters,
	fire = fire,
	withTelemetryService = withTelemetryService,
	reportStartedCounter = reportStartedCounter,
	reportEndedCounter = reportEndedCounter,
	reportVadStopCounter = reportVadStopCounter,
	reportPermissionCounter = reportPermissionCounter,
	reportTranscriptionCounter = reportTranscriptionCounter,
	reportMessageSentCounter = reportMessageSentCounter,
	reportSafetyReminderCounter = reportSafetyReminderCounter,
}