local InExperienceIntervention = script:FindFirstAncestor("InExperienceIntervention")
local parent = InExperienceIntervention.Parent

local IXPService = game:GetService("IXPService")
local LocalizationService = game:GetService("LocalizationService")

local React = require(parent.React)

local AppUserLayers = require(parent.ExperimentLayers).AppUserLayers
local genericInterventionDialog = require(parent.InterventionShared).Components.GenericInterventionDialog
local useTimeoutInfoBinding = require(parent.InterventionShared).Hooks.useTimeoutInfoBinding
local InterventionAnalytics = require(parent.InterventionShared).InterventionAnalytics
local useParsedBadUtterances = require(parent.InterventionShared).Hooks.useParsedBadUtterances
local Localization = require(parent.RobloxAppLocales).Localization
local localization = Localization.new(LocalizationService.RobloxLocaleId)

local FFlagNotApprovedPageIXPExposure = require(parent.SharedFlags).FFlagNotApprovedPageIXPExposure

local Types = require(InExperienceIntervention.Utils.Types)

local function ChatTimeoutCustomDialogV2(props)
	local moderationDetail = props.moderationDetail

	React.useEffect(function()
		if FFlagNotApprovedPageIXPExposure and game:GetEngineFeature("EnableLogFlagLinkedUserLayerExposure") then
			IXPService:LogFlagLinkedUserLayerExposure(AppUserLayers.NotApprovedPageUserIDLayer)
		end
	end, {})

	local timeoutInfoBinding = useTimeoutInfoBinding(moderationDetail.endDate, moderationDetail.duration)
	local heading = timeoutInfoBinding.heading
	local description = timeoutInfoBinding.description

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
		titleText = heading:map(function(value)
			return value
		end),
		isAppealable = true,
		bodyText = description:map(function(value)
			return value
		end),
		evidence = evidence,
		violationReason = violationReason,
		onDismiss = props.onDismiss,
		dsaMessage = consequenceTransparencyMessage,
		interventionId = interventionId,
		acknowledgeable = acknowledgeable,
		eventId = interventionId,
		durationForAnalytics = moderationDetail.duration / 1_000_000_000,
		interventionTypeForAnalytics = InterventionAnalytics.Constants.InterventionTypes.Timeout,
	})
end

return React.memo(ChatTimeoutCustomDialogV2)