local InterventionShared = script:FindFirstAncestor("InterventionShared")
local parent = InterventionShared.Parent

local IXPService = game:GetService("IXPService")

local React = require(parent.React)
local useCallback = React.useCallback
local useEffect = React.useEffect
local useRef = React.useRef

local AppUserLayers = require(parent.ExperimentLayers).AppUserLayers
local Constants = require(InterventionShared.Utils.Constants)
local determineAppealsState = require(InterventionShared.Utils.determineAppealsState)
local determineUFRInterventionType = require(InterventionShared.Utils.determineUFRInterventionType)
local GenericInterventionDialog = require(InterventionShared.Components.genericComponents.GenericInterventionDialog)
local Types = require(InterventionShared.Utils.Types)
local useParsedBadUtterances = require(InterventionShared.Hooks.useParsedBadUtterances)
local useRestrictionEndDateInfo = require(InterventionShared.Hooks.useRestrictionEndDateInfo)

local FFlagUFRFriendsChatIXPExposure = require(InterventionShared.Flags.FFlagUFRFriendsChatIXPExposure)

local FFlagUFRRunUnlessFeatureRestricted = require(parent.UniversalFeatureRestrictions.FFlagUFRRunUnlessFeatureRestricted)
local FFlagUFRSupportDisclaimerVariant = require(InterventionShared.Flags.FFlagUFRSupportDisclaimerVariant)

local function UniversalFeatureRestrictionDialog(props)
	local moderationDetail = props.moderationDetail
	local consequenceTransparencyMessage = moderationDetail.consequenceTransparencyMessage
	local interventionId = moderationDetail.interventionId
	local acknowledgeable = moderationDetail.acknowledgeable
	local badUtterances = moderationDetail.badUtterances
	local labelTranslationKey = moderationDetail.labelTranslationKey
	local violation = moderationDetail.violation

	local messageToUser
	if props.abuseVector == Constants.AbuseVectorType.RobloxExperienceKick then
		messageToUser = moderationDetail.messageToUser
	end

	local interventionTypeForAnalytics = determineUFRInterventionType(moderationDetail.punishmentTypeDescription)

	local parsedBadUtterances = useParsedBadUtterances(badUtterances or {}, {
		labelTranslationKey = labelTranslationKey,
	})
	local evidence = table.concat(parsedBadUtterances.textItems, "\n")
	local violationReason = table.concat(parsedBadUtterances.abuseTypes, ", ")

	local restrictionEndDateInfo = useRestrictionEndDateInfo(moderationDetail.endDate)
	local appealsState = determineAppealsState({
		onAppeal = props.onAppeal,
		beginDate = moderationDetail.beginDate,
		endDate = moderationDetail.endDate,
		acknowledgeable = acknowledgeable,
	})

	useEffect(function()
		if
			FFlagUFRFriendsChatIXPExposure
			and props.abuseVector == Constants.AbuseVectorType.PartyChat
			and game:GetEngineFeature("EnableLogFlagLinkedUserLayerExposure")
		then
			IXPService:LogFlagLinkedUserLayerExposure(AppUserLayers.FriendsChatRestrictionUserIDLayer)
		end

		if props.onShownCallback then
			props.onShownCallback()
		end
	end, {})

	local v
	if FFlagUFRRunUnlessFeatureRestricted then
		local ref = useRef(false)
		v = ref

		useEffect(function()
			local onClosedCallback = props.onClosedCallback
			ref.current = false
			return function()
				if onClosedCallback then
					onClosedCallback(ref.current)
				end
			end
		end, { props.onClosedCallback })
	end

	local onDismiss = useCallback(function()
		if FFlagUFRRunUnlessFeatureRestricted and v then
			v.current = true
		end
		props.onDismiss()
		if props.onDismissCallback then
			props.onDismissCallback()
		end
	end, {
		props.onDismiss,
		props.onDismissCallback,
		if FFlagUFRRunUnlessFeatureRestricted then v else nil,
	})

	local titleOverride = props.titleOverride or moderationDetail.title or ""
	local bodyOverride = props.bodyOverride or moderationDetail.body or ""

	return React.createElement(GenericInterventionDialog, {
		titleText = titleOverride,
		bodyText = bodyOverride,
		userNote = messageToUser,
		isAppealable = appealsState.isAppealable,
		evidence = evidence,
		violationReason = violationReason,
		onDismiss = onDismiss,
		dsaMessage = consequenceTransparencyMessage,
		interventionId = interventionId,
		acknowledgeable = acknowledgeable,
		eventId = props.analyticsEventId or interventionId,
		interventionTypeForAnalytics = interventionTypeForAnalytics,
		abuseVectorForAnalytics = props.abuseVector,
		useDetailedLayout = true,
		formattedEndDate = restrictionEndDateInfo.formattedEndDate,
		countdownText = restrictionEndDateInfo.countdownText,
		onAppeal = props.onAppeal,
		onAcknowledgementSuccess = props.onAcknowledgementSuccess,
		onAcknowledgementFailure = props.onAcknowledgementFailure,
		shouldOpenAppealsPortal = appealsState.shouldOpenAppealsPortal,
		disclaimerVariant = if FFlagUFRSupportDisclaimerVariant then props.disclaimerVariant else nil,
		violationUid = if violation then violation.uid else nil,
	})
end

return React.memo(UniversalFeatureRestrictionDialog)