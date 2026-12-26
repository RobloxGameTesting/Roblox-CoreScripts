local InExperienceIntervention = script:FindFirstAncestor("InExperienceIntervention")
local parent = InExperienceIntervention.Parent

local constants = require(parent.InterventionShared).Utils.Constants

local experienceChatInterventionShownSignal = require(parent.InterventionShared).Signals.experienceChatInterventionShownSignal

local FFlagExpChatDictationStopOnSafetyIntervention = require(parent.SharedFlags).FFlagExpChatDictationStopOnSafetyIntervention
local Types = require(InExperienceIntervention.Utils.Types)
local InExperienceInterventionAnalytics = require(InExperienceIntervention.InExperienceInterventionAnalytics)

local ChatToastNudgeConfig = {}
ChatToastNudgeConfig.configName = "ChatToastNudge"

function ChatToastNudgeConfig.shouldTriggerVisualTreatment(data): boolean
	return data.type == constants.NotificationDialogType.Nudge
		and data.modalType == constants.NotificationModalType.Toast
		and data.abuseVector == constants.AbuseVectorType.ExperienceChat
end
function ChatToastNudgeConfig.shouldTriggerBehavioralTreatment(_): boolean
	return false
end
function ChatToastNudgeConfig.shouldTriggerEventReceived(data): boolean
	return data.type == constants.NotificationDialogType.Nudge
		and data.modalType == constants.NotificationModalType.Toast
		and data.abuseVector == constants.AbuseVectorType.ExperienceChat
end
function ChatToastNudgeConfig.onTriggerVisualTreatment(callback, detail)
	callback({
		type = constants.UIStateActions.ToggleNotificationDialog,
		treatmentType = constants.TreatmentType.ChatNudgeToast,
		isShown = true,
		detail = detail,
	})
	if FFlagExpChatDictationStopOnSafetyIntervention then
		experienceChatInterventionShownSignal:fire()
	end
end
function ChatToastNudgeConfig.onTriggerBehavioralTreatment(_) end
function ChatToastNudgeConfig.onTriggerEventReceived(data)
	InExperienceInterventionAnalytics.sendAnalyticsEvent(
		InExperienceInterventionAnalytics.Constants.EventTypes.ToastMessageReceived,
		InExperienceInterventionAnalytics.Constants.InterventionTypes.Nudge,
		DateTime.now().UnixTimestampMillis,
		data.decisionEventId,
		data.evidence,
		data.timeoutDurationSeconds
	)
end

return ChatToastNudgeConfig