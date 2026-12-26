local InExperienceIntervention = script:FindFirstAncestor("InExperienceIntervention")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local parent = InExperienceIntervention.Parent
local EventIngestService = game:GetService("EventIngestService")
local eventIngest = require(parent.Analytics).AnalyticsReporters.EventIngest
local Cryo = require(parent.Cryo)

local object = eventIngest.new(EventIngestService)

local constants = {
	InterventionTypes = {
		Nudge = "INTERVENTION_CHAT_NUDGE",
		Timeout = "INTERVENTION_CHAT_TIMEOUT",
		PartyChatNudge = "INTERVENTION_PARTY_CHAT_NUDGE",
		PartyChatTimeout = "INTERVENTION_PARTY_CHAT_TIMEOUT",
		DictationSafetyReminder = "INTERVENTION_DICTATION_SAFETY_REMINDER",
	},

	EventTypes = {
		AppealClicked = "EVENT_APPEAL_CLICKED",
		CtaClicked = "EVENT_CTA_CLICKED",
		ModalAppeared = "EVENT_MODAL_APPEARED",
		ModalMessageReceived = "EVENT_MODAL_MESSAGE_RECEIVED",
		ToastMessageReceived = "EVENT_TOAST_MESSAGE_RECEIVED",
		NudgeToastAppeared = "EVENT_NUDGE_TOAST_APPEARED",
		NudgeToastDismissed = "EVENT_NUDGE_TOAST_DISMISSED",
		ChatAttemptToastAppeared = "EVENT_CHAT_ATTEMPT_TOAST_APPEARED",
		ChatAttemptToastDismissed = "EVENT_CHAT_ATTEMPT_TOAST_DISMISSED",
		DictationSafetyReminderToastAppeared = "EVENT_DICTATION_SAFETY_REMINDER_TOAST_APPEARED",
		DictationSafetyReminderToastDismissed = "EVENT_DICTATION_SAFETY_REMINDER_TOAST_DISMISSED",
		GetModerationDetailFailed = "EVENT_GET_MODERATION_DETAIL_FAILED",
	},
	EventContext = "InExperienceInterventionEvent",
	EventName = "InExperienceInterventionEvent",
}

local userId = 0
if LocalPlayer then
	userId = LocalPlayer.UserId
end

local function fn(event_type, intervention_type, p, event_id, evidence, timeout_duration_seconds, err, acknowledgeable)
	local unixTimestampMillis = DateTime.now().UnixTimestampMillis
	local v = {
		user_id = userId,
		timestamp_milliseconds = unixTimestampMillis,
		event_type = event_type,
		intervention_type = intervention_type,
		event_id = event_id,
		evidence = evidence,
		timeout_duration_seconds = timeout_duration_seconds,
		acknowledgeable = acknowledgeable,
	}

	if
		event_type == constants.EventTypes.CtaClicked
		or event_type == constants.EventTypes.AppealClicked
		or event_type == constants.EventTypes.NudgeToastDismissed
		or event_type == constants.EventTypes.ChatAttemptToastDismissed
		or event_type == constants.EventTypes.DictationSafetyReminderToastDismissed
	then
		v = Cryo.Dictionary.join({
			time_to_interact_seconds = (unixTimestampMillis - p) / 1000,
		}, v)
	end

	if event_type == constants.EventTypes.GetModerationDetailFailed then
		v = Cryo.Dictionary.join({ error = err }, v)
	end

	return v
end

local function sendAnalyticsEvent(
	event_type,
	intervention_type,
	p,
	event_id,
	evidence,
	timeout_duration_seconds,
	err,
	acknowledgeable
)
	object:sendEventDeferred(
		constants.EventContext,
		constants.EventName,
		fn(event_type, intervention_type, p, event_id, evidence, timeout_duration_seconds, err, acknowledgeable)
	)
end

return {
	sendAnalyticsEvent = sendAnalyticsEvent,
	Constants = constants,
}