local InExperienceIntervention = script:FindFirstAncestor("InExperienceIntervention")
local parent = InExperienceIntervention.Parent

local AbuseVector = require(parent.UniversalFeatureRestrictions.AbuseVector)
local constants = require(parent.InterventionShared).Utils.Constants
local InterventionAnalytics = require(parent.InterventionShared).InterventionAnalytics
local interventionTreatmentShownSignal = require(parent.InterventionShared).Signals.interventionTreatmentShownSignal
local partyChatTimeoutReceivedSignal = require(parent.InterventionShared).Signals.partyChatTimeoutReceivedSignal

local showFeatureRestrictionFromRealtime = require(parent.UniversalFeatureRestrictions.showFeatureRestrictionFromRealtime)

local FFlagAppChatReactiveFeatureRestrictions = require(parent.SharedFlags).FFlagAppChatReactiveFeatureRestrictions

local Types = require(InExperienceIntervention.Utils.Types)

local function onPartyChatNudgeUFRAppeal() end
local function onPartyChatNudgeUFRShown()
	interventionTreatmentShownSignal:fire(constants.TreatmentType.PartyChatNudgeDialog)
end
local function onPartyChatNudgeAcknowledgementSuccess()
	partyChatTimeoutReceivedSignal:fire(nil)
end

local PartyChatDialogNudgeConfig = {}
PartyChatDialogNudgeConfig.configName = "PartyChatDialogNudge"

function PartyChatDialogNudgeConfig.shouldTriggerVisualTreatment(data): boolean
	return data.type == constants.NotificationDialogType.Nudge
		and data.modalType == constants.NotificationModalType.Dialog
		and data.abuseVector == constants.AbuseVectorType.PartyChat
end
function PartyChatDialogNudgeConfig.shouldTriggerBehavioralTreatment(data)
	return FFlagAppChatReactiveFeatureRestrictions
		and data.type == constants.NotificationDialogType.Nudge
		and data.modalType == constants.NotificationModalType.Dialog
		and data.abuseVector == constants.AbuseVectorType.PartyChat
		and data.acknowledgeable == true
end
function PartyChatDialogNudgeConfig.shouldTriggerEventReceived(data): boolean
	return data.type == constants.NotificationDialogType.Nudge
		and data.modalType == constants.NotificationModalType.Dialog
		and data.abuseVector == constants.AbuseVectorType.PartyChat
end
function PartyChatDialogNudgeConfig.onTriggerVisualTreatment(_, p)
	showFeatureRestrictionFromRealtime(AbuseVector.PartyChat, p, {
		onAppeal = onPartyChatNudgeUFRAppeal,
		onShown = onPartyChatNudgeUFRShown,
		onAcknowledgementSuccess =
			if FFlagAppChatReactiveFeatureRestrictions then onPartyChatNudgeAcknowledgementSuccess else nil,
	})
end
function PartyChatDialogNudgeConfig.onTriggerBehavioralTreatment(_)
	partyChatTimeoutReceivedSignal:fire(nil)
end
function PartyChatDialogNudgeConfig.onTriggerEventReceived(p)
	InterventionAnalytics.sendAnalyticsEvent(InterventionAnalytics.TelemetryConfigs.MessageReceived, {
		eventType = InterventionAnalytics.Constants.EventTypes.ModalMessageReceived,
		counterNamespace = InterventionAnalytics.Constants.CounterNamespaceTypes.PartyChat,
		interventionType = InterventionAnalytics.Constants.InterventionTypes.PartyChatNudge,
		renderedTimestamp = DateTime.now().UnixTimestampMillis,
		eventId = p.decisionEventId,
		duration = p.timeoutDurationSeconds,
		placement = constants.InterventionPlacementType.InExperience,
	})
end

return PartyChatDialogNudgeConfig