local InterventionShared = script:FindFirstAncestor("InterventionShared")
local Players = game:GetService("Players")
local parent = InterventionShared.Parent
local Cryo = require(parent.Cryo)
local LoggingProtocol = require(parent.LoggingProtocol)
local default = LoggingProtocol.default

local constants = {
	InterventionTypes = {
		Nudge = "INTERVENTION_CHAT_NUDGE",
		Timeout = "INTERVENTION_CHAT_TIMEOUT",
		PartyChatNudge = "INTERVENTION_PARTY_CHAT_NUDGE",
		PartyChatTimeout = "INTERVENTION_PARTY_CHAT_TIMEOUT",
		UFRNudge = "INTERVENTION_UFR_NUDGE",
		UFRTimeout = "INTERVENTION_UFR_TIMEOUT",
	},
	CounterNamespaceTypes = { PartyChat = "PartyChat" },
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
		DialogInterventionDismissSuccess = "EVENT_DIALOG_INTERVENTION_DISMISS_SUCCESS",
		DialogInterventionDismissFailed = "EVENT_DIALOG_INTERVENTION_DISMISS_FAILED",
		GetModerationDetailFailed = "EVENT_GET_MODERATION_DETAIL_FAILED",
	},
	EventContext = "InExperienceInterventionEvent",
	EventName = "InExperienceInterventionEvent",
}

local function formatCustomFields(data)
	local eventType = data.eventType
	local interventionType = data.interventionType
	local renderedTimestamp = data.renderedTimestamp
	local eventId = data.eventId
	local evidence = data.evidence
	local duration = data.duration
	local acknowledgeable = data.acknowledgeable
	local userId = Players and Players.LocalPlayer and Players.LocalPlayer.UserId or 0

	local unixTimestampMillis = DateTime.now().UnixTimestampMillis
	local v = {
		user_id = tostring(userId),
		timestamp_milliseconds = tostring(unixTimestampMillis),
		event_type = eventType,
		intervention_type = interventionType,
		event_id = eventId,
		evidence = evidence,
		timeout_duration_seconds = if duration ~= nil then tostring(duration) else nil,
		placement = data.placement,
	}

	if acknowledgeable ~= nil then
		v = Cryo.Dictionary.join({ acknowledgeable = tostring(acknowledgeable) }, v)
	end

	if data.abuseVector ~= nil then
		v = Cryo.Dictionary.join({ abuse_vector = data.abuseVector }, v)
	end

	if
		eventType == constants.EventTypes.CtaClicked
		or eventType == constants.EventTypes.AppealClicked
		or eventType == constants.EventTypes.NudgeToastDismissed
		or eventType == constants.EventTypes.ChatAttemptToastDismissed
	then
		v = Cryo.Dictionary.join({
			time_to_interact_seconds = tostring((unixTimestampMillis - renderedTimestamp) / 1000),
		}, v)
	end

	if
		eventType == constants.EventTypes.DialogInterventionDismissFailed
		or eventType == constants.EventTypes.GetModerationDetailFailed
	then
		v = Cryo.Dictionary.join({ error = data.error }, v)
	end

	return v
end

local event = {
	eventName = constants.EventName,
	backends = { LoggingProtocol.TelemetryBackends.EventIngest },
	formatCustomFields = formatCustomFields,
}

local function fn(counterSuffix: string)
	return {
		counterSuffix = counterSuffix,
		backends = { LoggingProtocol.TelemetryBackends.Counter },
		formatCustomFields = function(data)
			return {
				eventType = data.eventType,
				interventionType = data.interventionType,
				placement = data.placement,
			}
		end,
	}
end

local function sendAnalyticsEvent(data, p)
	local loggingTypes = data.loggingTypes

	if loggingTypes.Event then
		local event = loggingTypes.Event
		local formattedCustomFields = event.formatCustomFields(p)

		default:logRobloxTelemetryEvent({
			eventName = event.eventName,
			backends = event.backends,
			throttlingPercentage = data.throttlingPercentage,
			lastUpdated = data.lastUpdated,
			description = data.description,
			links = data.links,
		}, event.standardizedFields or {}, formattedCustomFields)
	end

	if loggingTypes.Counter then
		local counter = loggingTypes.Counter
		local formattedCustomFields = counter.formatCustomFields(p)
		local counterNamespace = p.counterNamespace or "Unknown"

		default:logRobloxTelemetryCounter({
			eventName = `Intervention.{counterNamespace}.{counter.counterSuffix}`,
			backends = counter.backends,
			throttlingPercentage = data.throttlingPercentage,
			lastUpdated = data.lastUpdated,
			description = data.description,
			links = data.links,
		}, 1, formattedCustomFields)
	end
end

return {
	sendAnalyticsEvent = sendAnalyticsEvent,
	Constants = constants,
	TelemetryConfigs = {
		MessageReceived = {
			loggingTypes = {
				Event = event,
				Counter = fn("Message.Received"),
			},
			throttlingPercentage = 10000,
			lastUpdated = { 2025, 3, 25 },
			description = "Intervention RTN message Received",
		},
		DialogRendered = {
			loggingTypes = {
				Event = event,
				Counter = fn("Dialog.Rendered"),
			},
			throttlingPercentage = 10000,
			lastUpdated = { 2025, 3, 25 },
			description = "Intervention Dialog Rendered",
		},
		DialogCtaClicked = {
			loggingTypes = {
				Event = event,
				Counter = fn("Dialog.Button.Cta"),
			},
			throttlingPercentage = 10000,
			lastUpdated = { 2025, 3, 25 },
			description = "Intervention Dialog CTA Clicked",
		},
		DialogAppealClicked = {
			loggingTypes = {
				Event = event,
				Counter = fn("Dialog.Button.Appeal"),
			},
			throttlingPercentage = 10000,
			lastUpdated = { 2025, 3, 25 },
			description = "Intervention Dialog Appeal Clicked",
		},
		DialogInterventionDismissSuccess = {
			loggingTypes = { Event = event },
			throttlingPercentage = 10000,
			lastUpdated = { 2025, 10, 20 },
			description = "Intervention Dialog Intervention Dismiss Success",
		},
		DialogInterventionDismissFailed = {
			loggingTypes = { Event = event },
			throttlingPercentage = 10000,
			lastUpdated = { 2025, 10, 20 },
			description = "Intervention Dialog Intervention Dismiss Failed",
		},
		GetModerationDetailFailed = {
			loggingTypes = { Event = event },
			throttlingPercentage = 10000,
			lastUpdated = { 2026, 3, 27 },
			description = "Intervention Get Moderation Detail Failed",
		},
	},
}