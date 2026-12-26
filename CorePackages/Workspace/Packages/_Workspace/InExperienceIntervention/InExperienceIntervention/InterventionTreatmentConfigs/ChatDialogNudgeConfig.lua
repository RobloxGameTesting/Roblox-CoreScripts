local InExperienceIntervention = script:FindFirstAncestor("InExperienceIntervention")
local parent = InExperienceIntervention.Parent

local constants = require(parent.InterventionShared).Utils.Constants

local experienceChatInterventionShownSignal = require(parent.InterventionShared).Signals.experienceChatInterventionShownSignal

local FFlagExpChatDictationStopOnSafetyIntervention = require(parent.SharedFlags).FFlagExpChatDictationStopOnSafetyIntervention
local Types = require(InExperienceIntervention.Utils.Types)
local InExperienceInterventionAnalytics = require(InExperienceIntervention.InExperienceInterventionAnalytics)

local ChatDialogNudgeConfig = {}
ChatDialogNudgeConfig.configName = "ChatDialogNudge"

function ChatDialogNudgeConfig.shouldTriggerVisualTreatment(data): boolean
	return data.type == constants.NotificationDialogType.Nudge
		and data.modalType == constants.NotificationModalType.Dialog
		and data.abuseVector == constants.AbuseVectorType.ExperienceChat
		and not data.acknowledgeable
end
function ChatDialogNudgeConfig.shouldTriggerBehavioralTreatment(_): boolean
	return false
end
function ChatDialogNudgeConfig.shouldTriggerEventReceived(data): boolean
	return data.type == constants.NotificationDialogType.Nudge
		and data.modalType == constants.NotificationModalType.Dialog
		and data.abuseVector == constants.AbuseVectorType.ExperienceChat
end
function ChatDialogNudgeConfig.onTriggerVisualTreatment(callback, detail)
	callback({
		type = constants.UIStateActions.ToggleNotificationDialog,
		treatmentType = constants.TreatmentType.ChatNudgeDialog,
		isShown = true,
		detail = detail,
	})
	if FFlagExpChatDictationStopOnSafetyIntervention then
		experienceChatInterventionShownSignal:fire()
	end
end
function ChatDialogNudgeConfig.onTriggerBehavioralTreatment(_) end
function ChatDialogNudgeConfig.onTriggerEventReceived(data)
	InExperienceInterventionAnalytics.sendAnalyticsEvent(
		InExperienceInterventionAnalytics.Constants.EventTypes.ModalMessageReceived,
		InExperienceInterventionAnalytics.Constants.InterventionTypes.Nudge,
		DateTime.now().UnixTimestampMillis,
		data.decisionEventId,
		data.evidence,
		data.timeoutDurationSeconds
	)
end

return ChatDialogNudgeConfig