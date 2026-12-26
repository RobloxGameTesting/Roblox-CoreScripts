local CaptureService = game:GetService("CaptureService")

local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local useOpenWebView = require(parent.WebViewUtils).useOpenWebView
local useLocalization = Localization.Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local DataHydration = require(parent.DataHydration)
local ExperienceGuidelines = require(parent.DataHydration.ExperienceGuidelines)
local UniverseConfiguration = require(parent.DataHydration.UniverseConfiguration)
local UniverseActivation = require(parent.DataHydration.UniverseActivation)
local GameConfigurationLabels = require(BuildExperience.utils.GameConfigurationLabels)
local ArchiveGameDialog = require(BuildExperience.Components.GameConfigurations.ArchiveGameDialog)
local ExperienceShareOverlays = require(BuildExperience.Components.ShareAudience.ExperienceShareOverlays)
local BuildMaturityBanner = require(BuildExperience.Components.GameConfigurations.BuildMaturityBanner.BuildMaturityBanner)
local ContentMaturityUtils = require(BuildExperience.utils.ContentMaturityUtils)
local GameConfigurationActions = require(BuildExperience.utils.GameConfigurationActions)
local refreshPublishEligibility = require(BuildExperience.utils.refreshPublishEligibility)
local useArchiveGameFlow = require(BuildExperience.utils.useArchiveGameFlow)
local useExperienceShareFlow = require(BuildExperience.utils.useExperienceShareFlow)
local useGamePermissions = require(BuildExperience.useGamePermissions)
local GameConfigurationList = require(script.Parent.Parent.GameConfigurationList.GameConfigurationList)
local PrivatePlaytesters = require(parent.DataHydration.PrivatePlaytesters)
local getPrivatePlaytestersStore = PrivatePlaytesters.getPrivatePlaytestersStore
local FFlagBuildExperiencePrivateInvites = require(BuildExperience.Flags.FFlagBuildExperiencePrivateInvites)
local FFlagBuildExperienceMonetizationNativeUI = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationNativeUI)
local FFlagBuildCheckGamePermissions = require(BuildExperience.Flags.FFlagBuildCheckGamePermissions)
local FFlagBuildExperienceConfigurationRowTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceConfigurationRowTelemetry)
local FFlagBuildExperienceUpdateVerbiage = require(BuildExperience.Flags.FFlagBuildExperienceUpdateVerbiage)
local sendConfigurationRowClick = require(BuildExperience.Telemetry.sendConfigurationRowClick)

local Text = Foundation.Text
local View = Foundation.View

local IconName = Foundation.Enums.IconName

local captureServiceStartUploadCoreScriptBypass = SharedFlags.FFlagMyStatsMediaSelector
	and CaptureService.PromptCaptureGalleryPermissionAsync
	and game:GetEngineFeature("CaptureServiceStartUploadCoreScriptBypass")

local PrivacyType = UniverseConfiguration.PrivacyType

local signal = Signals.createSignal(nil)

local function GameConfigurationContent(props)
	local testId = props.testId or "game-configuration-content"
	local localization = useLocalization({
		access = LocalizationStrings.GAME_CONFIGURATION_ACCESS,
		accessAndSharing = LocalizationStrings.GAME_CONFIGURATION_ACCESS_AND_SHARING,
		accessBody = LocalizationStrings.GAME_CONFIGURATION_ACCESS_BODY,
		archiveGame = LocalizationStrings.GAME_CONFIGURATION_ARCHIVE_GAME,
		audience = LocalizationStrings.GAME_CONFIGURATION_AUDIENCE,
		contentRating = LocalizationStrings.GAME_CONFIGURATION_CONTENT_RATING,
		creatorHub = LocalizationStrings.GAME_CONFIGURATION_CREATOR_HUB,
		creatorHubDescription = LocalizationStrings.GAME_CONFIGURATION_CREATOR_HUB_DESCRIPTION,
		gameConfiguration = LocalizationStrings.GAME_CONFIGURATION_GAME_CONFIGURATION,
		gameConfigurationBody = LocalizationStrings.GAME_CONFIGURATION_GAME_CONFIGURATION_BODY,
		salesOptions = LocalizationStrings.GAME_CONFIGURATION_SALES_OPTIONS,
		friendsOnlyAudience = LocalizationStrings.GAME_CONFIGURATION_AUDIENCE_FRIENDS_ONLY,
		gameDetails = LocalizationStrings.GAME_CONFIGURATION_GAME_DETAILS,
		gameDetailsBody = LocalizationStrings.GAME_CONFIGURATION_GAME_DETAILS_BODY,
		iconAndThumbnails = LocalizationStrings.GAME_CONFIGURATION_ICON_AND_THUMBNAILS,
		loading = LocalizationStrings.GAME_CONFIGURATION_LOADING,
		moreSettings = LocalizationStrings.GAME_CONFIGURATION_MORE_SETTINGS,
		privateAudience = LocalizationStrings.GAME_CONFIGURATION_AUDIENCE_PRIVATE,
		privateInvitesRowDescription = LocalizationStrings.PRIVATE_INVITES_ROW_DESCRIPTION,
		privateInvitesRowLoadError = LocalizationStrings.PRIVATE_INVITES_ROW_LOAD_ERROR,
		privateInvitesRowTitle = LocalizationStrings.PRIVATE_INVITES_ROW_TITLE,
		privateInvitesRowTitleEmpty = LocalizationStrings.PRIVATE_INVITES_ROW_TITLE_EMPTY,
		privateInvitesShareLink = LocalizationStrings.PRIVATE_INVITES_SHARE_LINK,
		publicAudience = LocalizationStrings.GAME_CONFIGURATION_AUDIENCE_PUBLIC,
		questionnaireRequiredBanner = LocalizationStrings.GAME_CONFIGURATION_QUESTIONNAIRE_REQUIRED_BANNER,
		titleAndDescription = LocalizationStrings.GAME_CONFIGURATION_TITLE_AND_DESCRIPTION,
		unknownAudience = LocalizationStrings.GAME_CONFIGURATION_AUDIENCE_UNKNOWN,
	})
	local localizationRoact = React.useContext(Localization.LocalizationRoactContext)
	local access = localization.access
	local accessAndSharing = localization.accessAndSharing
	local accessBody = localization.accessBody
	local archiveGame = localization.archiveGame
	local audience = localization.audience
	local contentRating = localization.contentRating
	local creatorHub = localization.creatorHub
	local creatorHubDescription = localization.creatorHubDescription
	local friendsOnlyAudience = localization.friendsOnlyAudience
	local gameDetails = localization.gameDetails
	local gameDetailsBody = localization.gameDetailsBody
	local iconAndThumbnails = localization.iconAndThumbnails
	local loading = localization.loading
	local privateAudience = localization.privateAudience
	local privateInvitesRowDescription = localization.privateInvitesRowDescription
	local privateInvitesRowLoadError = localization.privateInvitesRowLoadError
	local privateInvitesRowTitle = localization.privateInvitesRowTitle
	local privateInvitesRowTitleEmpty = localization.privateInvitesRowTitleEmpty
	local privateInvitesShareLink = localization.privateInvitesShareLink
	local publicAudience = localization.publicAudience
	local questionnaireRequiredBanner = localization.questionnaireRequiredBanner
	local titleAndDescription = localization.titleAndDescription
	local unknownAudience = localization.unknownAudience

	local gamePermissions
	if FFlagBuildCheckGamePermissions then
		gamePermissions = useGamePermissions({ universeId = props.universeId, isNewGame = props.isNewGame })
	end

	local v = not FFlagBuildCheckGamePermissions or gamePermissions.canPublish
	local v2 = not FFlagBuildCheckGamePermissions or gamePermissions.canMonetize
	local v3 = not FFlagBuildCheckGamePermissions or gamePermissions.canViewOnCreatorHub
	local openWebView = useOpenWebView()
	local archiveGameFlow = useArchiveGameFlow({ context = "settings" })

	local experienceShareFlow
	if FFlagBuildExperiencePrivateInvites then
		experienceShareFlow = useExperienceShareFlow(props.universeId, props.placeId)
	end

	local onShare = if experienceShareFlow ~= nil then experienceShareFlow.onShare else nil
	local fetchConfiguration = React.useMemo(function()
		return UniverseConfiguration.getUniverseConfigurationStore().getAndFetchConfiguration(props.universeId)
	end, { props.universeId })

	local fetchSummary = React.useMemo(function()
		if not FFlagBuildExperiencePrivateInvites then
			return nil
		end
		return UniverseConfiguration.getUniverseConfigurationStore().getAndFetchSummary(props.universeId)
	end, { props.universeId })
	local fetchDetailedGuidelines = React.useMemo(function()
		return ExperienceGuidelines.getExperienceGuidelinesStore().getAndFetchDetailedGuidelines(props.universeId)
	end, { props.universeId })
	local signalState = SignalsReact.useSignalState(fetchConfiguration.data)

	local signalState2 = SignalsReact.useSignalState(if fetchSummary ~= nil then fetchSummary.data else signal)
	local signalState3 = SignalsReact.useSignalState(fetchDetailedGuidelines.data)
	local isGroup = signalState2 ~= nil and signalState2.creatorType == "Group"
	local audience2 = if signalState then GameConfigurationLabels.getAudience(signalState) else nil

	local description = if signalState == nil then loading
		elseif audience2 == PrivacyType.Private then privateAudience
		elseif audience2 == PrivacyType.Public then publicAudience
		elseif audience2 == PrivacyType.FriendsOnly then friendsOnlyAudience
		else GameConfigurationLabels.getAudienceText(signalState) or unknownAudience

	local text
	local fetchEligibility = React.useMemo(function()
		return UniverseActivation.getUniverseActivationStore().getAndFetchEligibility(props.universeId)
	end, { props.universeId })
	local signalState4 = SignalsReact.useSignalState(fetchEligibility.data)
	local sealBroken = React.useMemo(function()
		return ContentMaturityUtils.isSealBroken(props.universeId)
	end, { signalState4, props.universeId })
	local contentUnrated = React.useMemo(function()
		return ContentMaturityUtils.isContentUnrated(props.universeId)
	end, { signalState4, props.universeId })

	local provisionalRating = if signalState4 then signalState4.provisionalRating else nil

	local v4 = contentUnrated and not sealBroken
	if sealBroken and contentUnrated then
		text = questionnaireRequiredBanner
	end

	local contentMaturityText = GameConfigurationLabels.getContentMaturityText(
		signalState3,
		provisionalRating,
		v4
	) or loading

	local onActivated = React.useCallback(function()
		openWebView(GameConfigurationActions.getCreatorHubConfigureUrl(props.universeId), creatorHub)
	end, { creatorHub, openWebView, props.universeId })

	local onActivated2 = React.useCallback(function()
		openWebView(GameConfigurationActions.getExperienceQuestionnaireUrl(props.universeId), creatorHub, function()
			refreshPublishEligibility(props.universeId)
		end)
	end, { creatorHub, openWebView, props.universeId })

	local rows = React.useMemo(
		function()
			return {
				{
					id = "icon-thumbnails",
					title = iconAndThumbnails,
					trailingIcon =
						if captureServiceStartUploadCoreScriptBypass then nil else IconName.ArrowUpRightFromSquare,
					onActivated = if captureServiceStartUploadCoreScriptBypass
						then props.onOpenMediaSelectionPage
						else onActivated,

					isDisabled = not captureServiceStartUploadCoreScriptBypass and not v3,
				},
				{
					id = "title-description",
					title = titleAndDescription,
					description = props.experienceName,
					trailingIcon = nil,
					onActivated = props.onOpenTitleDescriptionPage,
				},
			}
		end,
		{
			v3,
			onActivated,
			props.experienceName,
			props.onOpenMediaSelectionPage,
			props.onOpenTitleDescriptionPage,
			iconAndThumbnails,
			titleAndDescription,
		}
	)

	local onOpenPlaytestPicker = props.onOpenPlaytestPicker
	local onOpenPlaytestManagement = props.onOpenPlaytestManagement
	local v5 = FFlagBuildExperiencePrivateInvites
		and onOpenPlaytestPicker ~= nil
		and onOpenPlaytestManagement ~= nil
		and not isGroup

	local fetchInvitedPlayers = React.useMemo(function()
		if not v5 then
			return nil
		end
		return getPrivatePlaytestersStore(false).getAndFetchInvitedPlayers(props.universeId)
	end, { v5, props.universeId })

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return if fetchInvitedPlayers ~= nil then #fetchInvitedPlayers.players(p) else 0
		end)
	end, { fetchInvitedPlayers })
	local signalState5 = SignalsReact.useSignalState(computed)

	local computed2 = React.useMemo(function()
		return Signals.createComputed(function(p)
			return if fetchInvitedPlayers ~= nil then fetchInvitedPlayers.status(p) else "NotReady"
		end)
	end, { fetchInvitedPlayers })
	local signalState6 = SignalsReact.useSignalState(computed2)

	local MAX_INVITES = getPrivatePlaytestersStore(false).MAX_INVITES

	local v6
	if v5 then
		if signalState6 == "Ready" then
			local description2
			if signalState5 > 0 then
				description2 = localizationRoact:Format(LocalizationStrings.PRIVATE_INVITES_SENT, {
					INVITED_COUNT = signalState5,
					MAX_INVITES = MAX_INVITES,
				})
			end
			if signalState5 > 0 then
				v6 = {
					id = "playtest",
					title = privateInvitesRowTitle,
					description = description2,
					trailingIcon = nil,
					onActivated = onOpenPlaytestManagement,
				}
			else
				v6 = {
					id = "playtest",
					title = privateInvitesRowTitleEmpty,
					description = privateInvitesRowDescription,
					trailingIcon = nil,
					onActivated = onOpenPlaytestPicker,
				}
			end
		else
			v6 = {
				id = "playtest",
				title = privateInvitesRowTitle,
				description = if signalState6 == "Failed" then privateInvitesRowLoadError else loading,
				trailingIcon = nil,
				onActivated = nil,
			}
		end
	end

	local rows2 = React.useMemo(
		function()
			local list = {
				{
					id = "audience",
					title = audience,
					description = description,
					trailingIcon = nil,
					onActivated = props.onOpenAudiencePage,
					isDisabled = not v,
				},
			}
			if v6 ~= nil then
				table.insert(list, v6)

				table.insert(list, {
					id = "playtest-share-link",
					title = privateInvitesShareLink,
					trailingIcon = nil,
					onActivated = onShare,
				})
			end
			table.insert(list, {
				id = "content-rating",
				title = contentRating,
				description = contentMaturityText,
				trailingIcon = IconName.ArrowUpRightFromSquare,
				onActivated = onActivated2,
			})
			return list
		end,
		{
			description,
			v,
			contentMaturityText,
			onActivated2,
			v6,
			onShare,
			props.onOpenAudiencePage,
			audience,
			contentRating,
			privateInvitesShareLink,
		}
	)

	local rows3 = React.useMemo(function()
		return {
			{
				id = "creator-hub",
				title = creatorHub,
				description = creatorHubDescription,
				trailingIcon = IconName.ArrowUpRightFromSquare,
				onActivated = onActivated,
				isDisabled = not v3,
			},
		}
	end, { v3, creatorHub, creatorHubDescription, onActivated })

	local rows4 = {}
	if FFlagBuildExperienceMonetizationNativeUI then
		table.insert(rows4, {
			id = "sales-options",
			title = localization.salesOptions,
			onActivated = props.onOpenMonetizationPage,
			isDisabled = not v2,
		})
	end

	local onRowActivated = if FFlagBuildExperienceConfigurationRowTelemetry
		then React.useCallback(function(p: string)
			sendConfigurationRowClick("settings", {
				universeId = props.universeId,
				placeId = props.placeId,
				sessionId = props.sessionId,
			}, p)
		end, { props.universeId, props.placeId, props.sessionId })
		else nil

	local onActivated3 = React.useCallback(function()
		if FFlagBuildExperienceConfigurationRowTelemetry and onRowActivated ~= nil then
			onRowActivated("archive-game")
		end
		archiveGameFlow.requestArchive(props.universeId)
	end, { archiveGameFlow.requestArchive, props.universeId, onRowActivated })

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "col gap-xlarge size-full-0 auto-y padding-y-large",
		testId = testId,
	}, {
		GameDetails = React.createElement(GameConfigurationList, {
			layoutOrder = 1,
			title = gameDetails,
			body = gameDetailsBody,
			rows = rows,
			onRowActivated = onRowActivated,
			testId = `{testId}-game-details`,
		}),
		Access = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "col gap-medium size-full-0 auto-y" },
			{
				Configuration = React.createElement(GameConfigurationList, {
					layoutOrder = 1,

					title = if v5 then accessAndSharing else access,
					body = accessBody,
					rows = rows2,
					onRowActivated = onRowActivated,
					testId = `{testId}-access`,
				}),
				BuildMaturityBanner =
					if text ~= nil then React.createElement(BuildMaturityBanner, { text = text }) else nil,
			}
		),

		GameConfiguration = if FFlagBuildExperienceMonetizationNativeUI
			then React.createElement(GameConfigurationList, {
				layoutOrder = 3,
				title = localization.gameConfiguration,
				body = localization.gameConfigurationBody,
				rows = rows4,
				onRowActivated = onRowActivated,
				testId = `{testId}-game-configuration`,
			})
			else nil,

		CreatorHub = React.createElement(GameConfigurationList, {
			layoutOrder = if FFlagBuildExperienceMonetizationNativeUI then 4 else 3,
			title = if FFlagBuildExperienceUpdateVerbiage then localization.moreSettings else creatorHub,
			rows = rows3,
			onRowActivated = onRowActivated,
			testId = `{testId}-creator-hub`,
		}),
		ArchiveGame = React.createElement(View, {
			LayoutOrder = if FFlagBuildExperienceMonetizationNativeUI then 5 else 4,
			onActivated = onActivated3,
			stateLayer = {},
			tag = "row align-y-center size-full-0 auto-y padding-large stroke-standard stroke-default radius-large bg-surface-0",
			testId = `{testId}-archive-game`,
		}, {
			Label = React.createElement(Text, {
				LayoutOrder = 1,
				Text = archiveGame,
				tag = "fill auto-y text-title-medium text-align-x-left content-default",
			}),
		}),
		ArchiveDialog = React.createElement(ArchiveGameDialog, {
			isOpen = archiveGameFlow.isOpen,
			onArchive = archiveGameFlow.confirm,
			onCancel = archiveGameFlow.cancel,
		}),
		ShareOverlays = if FFlagBuildExperiencePrivateInvites and experienceShareFlow ~= nil
			then React.createElement(ExperienceShareOverlays, {
				activeDialog = experienceShareFlow.activeDialog,
				hasShareError = experienceShareFlow.hasShareError,
				onCancel = experienceShareFlow.onCancelDialog,
				onConfirmFriends = experienceShareFlow.onConfirmFriends,
				onConfirmPlaytesters = experienceShareFlow.onConfirmPlaytesters,
			})
			else nil,
	})
end

return GameConfigurationContent