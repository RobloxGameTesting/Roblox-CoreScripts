local InExperienceIntervention = script:FindFirstAncestor("InExperienceIntervention")
local parent = InExperienceIntervention.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local LocalizationRoactContext = require(parent.Localization).LocalizationRoactContext
local InExperienceInterventionAnalytics = require(InExperienceIntervention.InExperienceInterventionAnalytics)
local ChatInterventionGenericToast = require(InExperienceIntervention.Components.ChatInterventionGenericToast)

local function format(localizationRoact, p: string, p2: string) -- 2 equivalent calls inferred from this helper
	if localizationRoact == nil then
		return p2
	end
	local success, result = pcall(function()
		return localizationRoact:Format(p)
	end)
	if success and type(result) == "string" and result ~= "" then
		return result
	end
	return p2
end

local function DictationSafetyReminderToast()
	local localizationRoact = React.useContext(LocalizationRoactContext)
	local tokens = Foundation.Hooks.useTokens()

	return React.createElement(ChatInterventionGenericToast, {
		toastTitle = format( -- inferred equivalent call
			localizationRoact,
			"Feature.InExperienceIntervention.Heading.VoiceTypingMayBeTurnedOff",
			"Voice typing may be turned off if you break the rules"
		),
		toastBody = format( -- inferred equivalent call
			localizationRoact,
			"Feature.InExperienceIntervention.Description.KeepWordsKindCommunitySafe",
			"Keep your words kind and your community safe."
		),
		interventionType = InExperienceInterventionAnalytics.Constants.InterventionTypes.DictationSafetyReminder,
		toastAppearEventName = InExperienceInterventionAnalytics.Constants.EventTypes.DictationSafetyReminderToastAppeared,
		toastDismissEventName = InExperienceInterventionAnalytics.Constants.EventTypes.DictationSafetyReminderToastDismissed,
		iconColor = tokens.Color.Content.Emphasis.Color3,
	})
end

return DictationSafetyReminderToast