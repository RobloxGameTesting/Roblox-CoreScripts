local InExperienceIntervention = script:FindFirstAncestor("InExperienceIntervention")
local parent = InExperienceIntervention.Parent
local React = require(parent.React)
local constants = require(parent.InterventionShared).Utils.Constants
local useLocalization = require(parent.Localization).Hooks.useLocalization
local InExperienceInterventionAnalytics = require(InExperienceIntervention.InExperienceInterventionAnalytics)
local ChatInterventionGenericToast = require(InExperienceIntervention.Components.ChatInterventionGenericToast)

function ChatNudgeToast(props)
	local localization = useLocalization(constants.localizationKeys)

	return React.createElement(ChatInterventionGenericToast, {
		eventId = props.eventId,
		violatingChatLine = props.violatingChatLine,
		toastTitle = localization.ChatBreaksRulesText,
		toastBody = localization.TextChatMayBeSuspendedText,
		interventionType = InExperienceInterventionAnalytics.Constants.InterventionTypes.Nudge,
		toastAppearEventName = InExperienceInterventionAnalytics.Constants.EventTypes.NudgeToastAppeared,
		toastDismissEventName = InExperienceInterventionAnalytics.Constants.EventTypes.NudgeToastDismissed,
	})
end

return ChatNudgeToast