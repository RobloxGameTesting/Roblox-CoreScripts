local InExperienceIntervention = script:FindFirstAncestor("InExperienceIntervention")
local parent = InExperienceIntervention.Parent

local constants = require(parent.InterventionShared).Utils.Constants

local experienceChatInterventionShownSignal = require(parent.InterventionShared).Signals.experienceChatInterventionShownSignal

local FFlagExpChatDictationStopOnSafetyIntervention = require(parent.SharedFlags).FFlagExpChatDictationStopOnSafetyIntervention
local Types = require(InExperienceIntervention.Utils.Types)
local InExperienceInterventionAnalytics = require(InExperienceIntervention.InExperienceInterventionAnalytics)

local ChatTimeoutConfig = {}
ChatTimeoutConfig.configName = "ChatTimeout"

function ChatTimeoutConfig.shouldTriggerVisualTreatment(data): boolean
	return data.type == constants.NotificationDialogType.Timeout
		and data.abuseVector == constants.AbuseVectorType.ExperienceChat
		and not data.acknowledgeable
end
function ChatTimeoutConfig.shouldTriggerBehavioralTreatment(p): boolean
	return p.type == constants.NotificationDialogType.Timeout
		and p.abuseVector == constants.AbuseVectorType.ExperienceChat
end
function ChatTimeoutConfig.shouldTriggerEventReceived(p): boolean
	return p.type == constants.NotificationDialogType.Timeout
		and p.abuseVector == constants.AbuseVectorType.ExperienceChat
end
function ChatTimeoutConfig.onTriggerVisualTreatment(callback, detail)
	callback({
		type = constants.UIStateActions.ToggleNotificationDialog,
		treatmentType = constants.TreatmentType.ChatTimeoutDialog,
		isShown = true,
		detail = detail,
	})
	if FFlagExpChatDictationStopOnSafetyIntervention then
		experienceChatInterventionShownSignal:fire()
	end
end
function ChatTimeoutConfig.onTriggerBehavioralTreatment(_) end
function ChatTimeoutConfig.onTriggerEventReceived(data)
	InExperienceInterventionAnalytics.sendAnalyticsEvent(
		InExperienceInterventionAnalytics.Constants.EventTypes.ModalMessageReceived,
		InExperienceInterventionAnalytics.Constants.InterventionTypes.Timeout,
		DateTime.now().UnixTimestampMillis,
		data.decisionEventId,
		data.evidence,
		data.timeoutDurationSeconds
	)
end

return ChatTimeoutConfig