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

local function onPartyChatTimeoutUFRShown()
	interventionTreatmentShownSignal:fire(constants.TreatmentType.PartyChatTimeoutDialog)
end
local function onPartyChatTimeoutAcknowledgementSuccess()
	partyChatTimeoutReceivedSignal:fire(nil)
end

local function onPartyChatTimeoutUFRAppeal() end

local PartyChatDialogTimeoutConfig = {}
PartyChatDialogTimeoutConfig.configName = "PartyChatDialogNudge"

function PartyChatDialogTimeoutConfig.shouldTriggerVisualTreatment(p): boolean
	return p.type == constants.NotificationDialogType.Timeout and p.abuseVector == constants.AbuseVectorType.PartyChat
end
function PartyChatDialogTimeoutConfig.shouldTriggerBehavioralTreatment(p): boolean
	return p.type == constants.NotificationDialogType.Timeout and p.abuseVector == constants.AbuseVectorType.PartyChat
end
function PartyChatDialogTimeoutConfig.shouldTriggerEventReceived(p): boolean
	return p.type == constants.NotificationDialogType.Timeout and p.abuseVector == constants.AbuseVectorType.PartyChat
end
function PartyChatDialogTimeoutConfig.onTriggerVisualTreatment(_, p)
	showFeatureRestrictionFromRealtime(AbuseVector.PartyChat, p, {
		onAppeal = onPartyChatTimeoutUFRAppeal,
		onShown = onPartyChatTimeoutUFRShown,
		onAcknowledgementSuccess =
			if FFlagAppChatReactiveFeatureRestrictions then onPartyChatTimeoutAcknowledgementSuccess else nil,
	})
end
function PartyChatDialogTimeoutConfig.onTriggerBehavioralTreatment(p)
	partyChatTimeoutReceivedSignal:fire(p.vectorTargetId)
end
function PartyChatDialogTimeoutConfig.onTriggerEventReceived(p)
	InterventionAnalytics.sendAnalyticsEvent(InterventionAnalytics.TelemetryConfigs.MessageReceived, {
		eventType = InterventionAnalytics.Constants.EventTypes.ModalMessageReceived,
		counterNamespace = InterventionAnalytics.Constants.CounterNamespaceTypes.PartyChat,
		interventionType = InterventionAnalytics.Constants.InterventionTypes.PartyChatTimeout,
		renderedTimestamp = DateTime.now().UnixTimestampMillis,
		eventId = p.decisionEventId,
		duration = p.timeoutDurationSeconds,
		placement = constants.InterventionPlacementType.InExperience,
	})
end

return PartyChatDialogTimeoutConfig