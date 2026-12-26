local InExperienceIntervention = script:FindFirstAncestor("InExperienceIntervention")
local parent = InExperienceIntervention.Parent

local AbuseVector = require(parent.UniversalFeatureRestrictions.AbuseVector)
local constants = require(parent.InterventionShared).Utils.Constants
local voiceInterventionReceivedSignal = require(parent.InterventionShared).Signals.voiceInterventionReceivedSignal

local showFeatureRestrictionFromRealtime = require(parent.UniversalFeatureRestrictions.showFeatureRestrictionFromRealtime)

local Types = require(InExperienceIntervention.Utils.Types)

local function isVoiceRestriction(p): boolean
	return p.abuseVector == constants.AbuseVectorType.Voice
		and (p.type == constants.NotificationDialogType.Nudge or p.type == constants.NotificationDialogType.Timeout)
end

local function onVoiceRestrictionAppeal() end

local VoiceInterventionConfig = {}
VoiceInterventionConfig.configName = "VoiceIntervention"
VoiceInterventionConfig.shouldTriggerVisualTreatment = isVoiceRestriction
VoiceInterventionConfig.shouldTriggerBehavioralTreatment = isVoiceRestriction
function VoiceInterventionConfig.shouldTriggerEventReceived(_): boolean
	return false
end
function VoiceInterventionConfig.onTriggerVisualTreatment(_, p)
	showFeatureRestrictionFromRealtime(AbuseVector.Voice, p, { onAppeal = onVoiceRestrictionAppeal })
end

function VoiceInterventionConfig.onTriggerBehavioralTreatment(p)
	voiceInterventionReceivedSignal:fire(p)
end
function VoiceInterventionConfig.onTriggerEventReceived(_) end

return VoiceInterventionConfig