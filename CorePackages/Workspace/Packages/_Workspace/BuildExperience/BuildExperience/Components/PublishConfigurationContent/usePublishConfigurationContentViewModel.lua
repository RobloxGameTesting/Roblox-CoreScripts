local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local SignalsReact = require(parent.SignalsReact)
local useOpenWebView = require(parent.WebViewUtils).useOpenWebView
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local PublishConfigurationContentView = require(script.Parent.PublishConfigurationContentView)
local ExperienceGuidelines = require(parent.DataHydration.ExperienceGuidelines)
local UniverseActivation = require(parent.DataHydration.UniverseActivation)
local ContentMaturityUtils = require(BuildExperience.utils.ContentMaturityUtils)
local GameConfigurationActions = require(BuildExperience.utils.GameConfigurationActions)
local GameConfigurationLabels = require(BuildExperience.utils.GameConfigurationLabels)
local refreshPublishEligibility = require(BuildExperience.utils.refreshPublishEligibility)
local useGamePermissions = require(BuildExperience.useGamePermissions)
local FFlagBuildCheckGamePermissions = require(BuildExperience.Flags.FFlagBuildCheckGamePermissions)
local FFlagBuildExperienceConfigurationRowTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceConfigurationRowTelemetry)
local FFlagBuildExperienceSuggestedContentRating = require(BuildExperience.Flags.FFlagBuildExperienceSuggestedContentRating)
local sendConfigurationRowClick = require(BuildExperience.Telemetry.sendConfigurationRowClick)

local FFlagMyStatsMediaSelector = SharedFlags.FFlagMyStatsMediaSelector

local function usePublishConfigurationContentViewModel(data)
	local localization = useLocalization({
		creatorHub = LocalizationStrings.GAME_CONFIGURATION_CREATOR_HUB,
		loading = LocalizationStrings.GAME_CONFIGURATION_LOADING,
		questionnaireRequiredBanner = LocalizationStrings.GAME_CONFIGURATION_QUESTIONNAIRE_REQUIRED_BANNER,
	})
	local creatorHub = localization.creatorHub
	local loading = localization.loading
	local questionnaireRequiredBanner = localization.questionnaireRequiredBanner
	local openWebView = useOpenWebView()

	local gamePermissions
	if FFlagBuildCheckGamePermissions then
		gamePermissions = useGamePermissions({ universeId = data.universeId, isNewGame = data.isNewGame })
	end

	local experienceGuidelinesStore = ExperienceGuidelines.getExperienceGuidelinesStore()
	local fetchDetailedGuidelines = React.useMemo(function()
		return experienceGuidelinesStore.getAndFetchDetailedGuidelines(data.universeId)
	end, { experienceGuidelinesStore, data.universeId })
	local signalState = SignalsReact.useSignalState(fetchDetailedGuidelines.data)

	local buildMaturityBannerText

	local universeActivationStore = UniverseActivation.getUniverseActivationStore()
	local fetchEligibility = React.useMemo(function()
		return universeActivationStore.getAndFetchEligibility(data.universeId)
	end, { universeActivationStore, data.universeId })
	local signalState2 = SignalsReact.useSignalState(fetchEligibility.data)

	local contentUnrated = ContentMaturityUtils.isContentUnrated(data.universeId)
	local sealBroken = ContentMaturityUtils.isSealBroken(data.universeId)

	local provisionalRating = if signalState2 then signalState2.provisionalRating else nil
	local v = contentUnrated and not sealBroken
	if sealBroken and contentUnrated then
		buildMaturityBannerText = questionnaireRequiredBanner
	end

	local contentMaturityText = GameConfigurationLabels.getContentMaturityText(
		signalState,
		provisionalRating,
		v
	) or loading

	local callback = React.useCallback(function()
		openWebView(GameConfigurationActions.getCreatorHubConfigureUrl(data.universeId), creatorHub)
	end, { creatorHub, openWebView, data.universeId })

	local onOpenContentMaturity = React.useCallback(function()
		openWebView(GameConfigurationActions.getExperienceQuestionnaireUrl(data.universeId), creatorHub, function()
			refreshPublishEligibility(data.universeId)
		end)
	end, { creatorHub, openWebView, data.universeId })

	local v2 = if FFlagBuildExperienceConfigurationRowTelemetry
		then React.useCallback(function(p: string)
			sendConfigurationRowClick("publish", {
				universeId = data.universeId,
				placeId = data.placeId,
				sessionId = data.sessionId,
			}, p)
		end, { data.universeId, data.placeId, data.sessionId })
		else nil

	return {
		buildMaturityBannerText = buildMaturityBannerText,
		contentMaturityText = contentMaturityText,
		onOpenIconAndThumbnails = if FFlagMyStatsMediaSelector then data.onOpenMediaSelectionPage else callback,

		onOpenTitleDescriptionPage = data.onOpenTitleDescriptionPage,
		onOpenContentMaturity = onOpenContentMaturity,
		onOpenVersionTitleDescriptionPage = data.onOpenVersionTitleDescriptionPage,
		onOpenVersionHistory = data.onOpenVersionHistory,
		onRowActivated = if FFlagBuildExperienceConfigurationRowTelemetry then v2 else nil,
		isEditDisabled = FFlagBuildCheckGamePermissions and not gamePermissions.canEdit,
		isIconAndThumbnailsDisabled = FFlagBuildCheckGamePermissions
			and not FFlagMyStatsMediaSelector
			and not gamePermissions.canViewOnCreatorHub,
		suggestedRatingUniverseId =
			if FFlagBuildExperienceSuggestedContentRating and data.universeId > 0 then data.universeId else nil,

		layoutOrder = data.layoutOrder,
		testId = data.testId,
	}
end

return usePublishConfigurationContentViewModel