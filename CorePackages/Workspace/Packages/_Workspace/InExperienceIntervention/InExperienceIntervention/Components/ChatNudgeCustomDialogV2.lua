local InExperienceIntervention = script:FindFirstAncestor("InExperienceIntervention")
local parent = InExperienceIntervention.Parent

local IXPService = game:GetService("IXPService")
local LocalizationService = game:GetService("LocalizationService")

local React = require(parent.React)

local AppUserLayers = require(parent.ExperimentLayers).AppUserLayers
local genericInterventionDialog = require(parent.InterventionShared).Components.GenericInterventionDialog
local useLocalization = require(parent.Localization).Hooks.useLocalization
local InterventionAnalytics = require(parent.InterventionShared).InterventionAnalytics
local useParsedBadUtterances = require(parent.InterventionShared).Hooks.useParsedBadUtterances
local Localization = require(parent.RobloxAppLocales).Localization
local localization = Localization.new(LocalizationService.RobloxLocaleId)

local FFlagNotApprovedPageIXPExposure = require(parent.SharedFlags).FFlagNotApprovedPageIXPExposure

local constants = require(parent.InterventionShared).Utils.Constants
local Types = require(InExperienceIntervention.Utils.Types)

local function ChatNudgeCustomDialogV2(props)
	local localization2 = useLocalization(constants.localizationKeys)

	React.useEffect(function()
		if FFlagNotApprovedPageIXPExposure and game:GetEngineFeature("EnableLogFlagLinkedUserLayerExposure") then
			IXPService:LogFlagLinkedUserLayerExposure(AppUserLayers.NotApprovedPageUserIDLayer)
		end
	end, {})

	local moderationDetail = props.moderationDetail
	local consequenceTransparencyMessage = moderationDetail.consequenceTransparencyMessage
	local interventionId = moderationDetail.interventionId
	local acknowledgeable = moderationDetail.acknowledgeable
	local badUtterances = moderationDetail.badUtterances

	local parsedBadUtterances = useParsedBadUtterances(badUtterances or {}, { shouldAddPlayerName = true })
	local evidence = table.concat(parsedBadUtterances.textItems, "\n")
	local violationReason = table.concat(parsedBadUtterances.abuseTypes, ", ")

	if violationReason == "" then
		violationReason = localization:Format("Feature.NotApproved.Label.AbuseType.Other")
	end

	return React.createElement(genericInterventionDialog, {
		titleText = localization2.ChatBreaksRulesText,
		isAppealable = true,
		bodyText = localization2.TextChatMayBeSuspendedText,
		evidence = evidence,
		violationReason = violationReason,
		onDismiss = props.onDismiss,
		dsaMessage = consequenceTransparencyMessage,
		interventionId = interventionId,
		acknowledgeable = acknowledgeable,
		eventId = interventionId,
		interventionTypeForAnalytics = InterventionAnalytics.Constants.InterventionTypes.Nudge,
	})
end

return React.memo(ChatNudgeCustomDialogV2)