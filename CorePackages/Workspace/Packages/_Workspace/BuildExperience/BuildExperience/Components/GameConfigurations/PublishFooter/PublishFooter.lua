local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local GameDetail = require(parent.GameDetail)
local Navigation = require(parent.Navigation)
local React = require(parent.React)
local Responsive = require(parent.Responsive)
local SharedFlags = require(parent.SharedFlags)
local SignalsReact = require(parent.SignalsReact)
local useOpenWebView = require(parent.WebViewUtils).useOpenWebView
local useLocalization = require(parent.Localization).Hooks.useLocalization
local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local ExperienceGuidelines = require(parent.DataHydration.ExperienceGuidelines)
local PlaceVersionHistory = require(parent.DataHydration.PlaceVersionHistory)
local UniverseConfiguration = require(parent.DataHydration.UniverseConfiguration)
local UniverseActivation = require(parent.DataHydration.UniverseActivation)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local FIntBuildPostPublishSnackbarAutoDismissSeconds = require(BuildExperience.Flags.FIntBuildPostPublishSnackbarAutoDismissSeconds)
local FriendsOnlyShareDialog = require(BuildExperience.Components.ShareAudience.FriendsOnlyShareDialog)
local ContentMaturityUtils = require(BuildExperience.utils.ContentMaturityUtils)
local GameConfigurationActions = require(BuildExperience.utils.GameConfigurationActions)
local GameConfigurationLabels = require(BuildExperience.utils.GameConfigurationLabels)
local getGameDetailsNavigation = require(BuildExperience.utils.getGameDetailsNavigation)
local refreshPublishEligibility = require(BuildExperience.utils.refreshPublishEligibility)
local useClosableFocusRoot = require(BuildExperience.utils.useClosableFocusRoot)
local GetVersionInformationStore = require(BuildExperience.Stores.GetVersionInformationStore)
local useGamePermissions = require(BuildExperience.useGamePermissions)
local FFlagBuildCheckGamePermissions = require(BuildExperience.Flags.FFlagBuildCheckGamePermissions)

local Button = Foundation.Button
local Popover = Foundation.Popover
local Snackbar_DEPRECATED = Foundation.Snackbar_DEPRECATED
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local InputSize = Foundation.Enums.InputSize
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide
local PrivacyType = UniverseConfiguration.PrivacyType

local FFlagEnableShareSheet = SharedFlags.FFlagEnableShareSheet
local FFlagBuildPublishNavigationSheet = require(BuildExperience.Flags.FFlagBuildPublishNavigationSheet)
local FFlagBuildAdUpsell = require(BuildExperience.Flags.FFlagBuildAdUpsell)
local FFlagBuildExperiencePlaytestCardPublishCta = require(BuildExperience.Flags.FFlagBuildExperiencePlaytestCardPublishCta)
local FFlagBuildExperienceActionOutcomeTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceActionOutcomeTelemetry)
local FFlagBuildExperienceClickEventIds = require(BuildExperience.Flags.FFlagBuildExperienceClickEventIds)
local FFlagBuildExperienceSuggestedContentRating = require(BuildExperience.Flags.FFlagBuildExperienceSuggestedContentRating)

local BuildContentRating =
	if FFlagBuildExperienceSuggestedContentRating then require(parent.DataHydration.BuildContentRating) else nil

local useSuggestedContentRatingToast = if FFlagBuildExperienceSuggestedContentRating
	then require(BuildExperience.Components.SuggestedContentRatingCard.useSuggestedContentRatingToast)
	else nil

local GetAdUpsellEventStore = if FFlagBuildAdUpsell then require(BuildExperience.Stores.GetAdUpsellEventStore) else nil
local useStore = require(parent.RoactUtils).Hooks.RoactRodux.useStore
local getRootNavigation = Navigation.getRootNavigation
local useNavigation = Navigation.useNavigation
local OpenGameDetails = GameDetail.OpenGameDetails

local Debug = CreatorAgentChat.debug
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local ConfigurationActionTelemetry = require(BuildExperience.Telemetry.ConfigurationActionTelemetry)
local sharePublishedExperience = require(BuildExperience.utils.sharePublishedExperience)
local sharePublishedExperience2 = sharePublishedExperience.sharePublishedExperience
local useSharePublishedExperience = sharePublishedExperience.useSharePublishedExperience
local Action = ConfigurationActionTelemetry.Action
local Context = ConfigurationActionTelemetry.Context
local FailureReason = ConfigurationActionTelemetry.FailureReason
local Stage = ConfigurationActionTelemetry.Stage

local v = {}

local function isPublishedVersion(p): boolean -- 4 equivalent calls inferred from this helper
	if typeof(p) ~= "table" then
		return false
	end
	return p.status == "success" and typeof(p.version) == "string" and p.version ~= ""
end

local function buildPublicAudiences(audiences)
	local publicAudiences = {}
	local audiences2 = audiences or {}
	for _, audience in audiences2 do
		if audience ~= UniverseActivation.Audience.Public and audience ~= UniverseActivation.Audience.Friends then
			table.insert(publicAudiences, audience)
		end
	end
	table.insert(publicAudiences, UniverseActivation.Audience.Public)
	return publicAudiences
end

local function getPublishFailure(err, stage)
	local err2 = if type(err) == "table" then err else nil
	local publishFailure

	if err2 ~= nil and err2.stage == GameConfigurationActions.PublishFailureStage.SetAudience then
		publishFailure = {
			reason = if isPublishedVersion(err2.publishResult) -- inferred equivalent call
				then FailureReason.AudienceNotPublic
				else FailureReason.RequestFailed,
			stage = Stage.SetAudience,
			error = if err2.cause ~= nil then err2.cause else err,
		}
	else
		publishFailure = {
			reason = if err2 ~= nil and err2.responseCode == 16
				then FailureReason.AccountTooNew
				else FailureReason.RequestFailed,
			stage = stage,
			error = err,
		}
	end

	return publishFailure
end

local function PreviewButton(props)
	local localization = useLocalization({
		preview = LocalizationStrings.GAME_CONFIGURATION_PREVIEW,
	})
	local preview = localization.preview
	local store = useStore()
	local navigation = useNavigation()

	local onPreview = props.onPreview
	local onActivated = React.useCallback(
		function()
			if FFlagBuildExperienceActionOutcomeTelemetry then
				local v = { context = Context.PublishFooter }
				sendBuildExperienceEvent("PREVIEW_CLICK", props.telemetryIds, v)
			end
			local rootNavigation = getRootNavigation(navigation)
			OpenGameDetails(tostring(props.target.universeId), getGameDetailsNavigation(rootNavigation), {
				source = "BuildExperiencePublish",
			})(store)
			if onPreview then
				onPreview()
			end
		end,
		{
			navigation,
			props.target.universeId,
			store,
			onPreview,
			props.telemetryIds,
		}
	)

	return React.createElement(Button, {
		text = preview,
		size = InputSize.Medium,
		variant = ButtonVariant.Standard,
		fillBehavior = FillBehavior.Fill,
		onActivated = onActivated,
		width = UDim.new(1, 0),
		LayoutOrder = 2,
		testId = `{props.actionsTestId}-preview`,
	})
end

local function PublishFooter(props)
	local localization = useLocalization({
		accountTooNewError = LocalizationStrings.GAME_CONFIGURATION_PUBLISH_ACCOUNT_TOO_NEW_ERROR,
		creatorHub = LocalizationStrings.GAME_CONFIGURATION_CREATOR_HUB,
		linkCopied = LocalizationStrings.GAME_CONFIGURATION_LINK_COPIED,
		publish = LocalizationStrings.GAME_CONFIGURATION_PUBLISH,
		publishAudienceError = LocalizationStrings.GAME_CONFIGURATION_PUBLISH_AUDIENCE_ERROR,
		publishError = LocalizationStrings.GAME_CONFIGURATION_PUBLISH_ERROR,
		publishSuccess = LocalizationStrings.GAME_CONFIGURATION_PUBLISH_SUCCESS,
		share = LocalizationStrings.GAME_CONFIGURATION_SHARE,
		updateRating = LocalizationStrings.GAME_CONFIGURATION_UPDATE_RATING,
		suggestedRatingComing = if FFlagBuildExperienceSuggestedContentRating
			then LocalizationStrings.PUBLISH_SUGGESTED_RATING_COMING
			else nil,
	})

	local accountTooNewError = localization.accountTooNewError
	local creatorHub = localization.creatorHub
	local linkCopied = localization.linkCopied
	local localizationPublish = localization.publish
	local publishAudienceError = localization.publishAudienceError
	local publishError = localization.publishError
	local publishSuccess = localization.publishSuccess
	local suggestedRatingComing = localization.suggestedRatingComing
	local share = localization.share
	local updateRating = localization.updateRating
	local sharePublishedExperience = useSharePublishedExperience(props.target.universeId)
	local signalState = SignalsReact.useSignalState(PlaceVersionHistory.getPlaceVersionHistoryStore)
	local signalState2 = SignalsReact.useSignalState(UniverseConfiguration.getUniverseConfigurationStore)

	local signalState3 = SignalsReact.useSignalState(signalState2.getAndFetchConfiguration(props.target.universeId).data)
	local result = React.useMemo(function()
		return signalState2.getAndFetchSummary(props.target.universeId).data
	end, { signalState2, props.target.universeId })
	local signalState4 = SignalsReact.useSignalState(result)
	local audience = GameConfigurationLabels.getAudience(signalState3)

	local signalState5 = SignalsReact.useSignalState(UniverseActivation.getUniverseActivationStore)
	local signalState6 = signalState5
	local fetchEligibility = React.useMemo(function()
		return signalState5.getAndFetchEligibility(props.target.universeId)
	end, { signalState5, props.target.universeId })
	local signalState7 = SignalsReact.useSignalState(fetchEligibility.data)
	local contentUnrated = React.useMemo(function()
		return ContentMaturityUtils.isSealBroken(props.target.universeId)
			and ContentMaturityUtils.isContentUnrated(props.target.universeId)
	end, { signalState7, props.target.universeId })
	local openWebView = useOpenWebView()
	local isLoading, setIsLoading = React.useState(false)
	local title, setTitle = React.useState("")

	local gamePermissions
	if FFlagBuildCheckGamePermissions then
		gamePermissions = useGamePermissions({
			universeId = props.target.universeId,
			isNewGame = props.target.isNewGameTarget,
		})
	end

	local flag = false
	if FFlagBuildExperienceSuggestedContentRating then
		useSuggestedContentRatingToast(props.target.universeId, setTitle)

		local signalState8 = SignalsReact.useSignalState(BuildContentRating.getBuildContentRatingStore(false).getIsForbidden)
		flag = signalState8[props.target.universeId] == true
	end

	local v2 = FFlagBuildExperienceSuggestedContentRating
		and (not FFlagBuildCheckGamePermissions or gamePermissions.canEdit)
		and not flag
	local state, setState = React.useState(nil)
	local v3 = (
		title == publishSuccess
		or FFlagBuildExperienceSuggestedContentRating
			and suggestedRatingComing ~= nil
			and title == suggestedRatingComing
	)
		and props.target.placeId ~= nil
		and audience ~= nil
		and audience ~= PrivacyType.Private

	local telemetryIds = if FFlagBuildExperienceActionOutcomeTelemetry
		then React.useMemo(function()
			return {
				universeId = props.target.universeId,
				placeId = props.target.placeId,
				conversationId = props.target.sessionId,
			}
		end, { props.target.universeId, props.target.placeId, props.target.sessionId })
		else nil

	local onClose = React.useCallback(function()
		setTitle("")
		setState(nil)
	end, {})
	React.useEffect(function()
		if title == "" then
			return nil
		end

		local thread = task.delay(FIntBuildPostPublishSnackbarAutoDismissSeconds, setTitle, "")
		return function()
			task.cancel(thread)
		end
	end, { title })

	local onShare = React.useCallback(function()
		if props.target.placeId == nil then
			return
		end

		setState(nil)
		if FFlagEnableShareSheet then
			sharePublishedExperience(props.target.placeId)
		else
			local sharePublishedExperience3 = sharePublishedExperience2(props.target.placeId)
			if
				sharePublishedExperience3 ~= nil
				and sharePublishedExperience3.copiedToClipboard
				and linkCopied ~= nil
			then
				setTitle(linkCopied)
			end
		end
	end, { linkCopied, props.target.placeId, sharePublishedExperience })

	local onActivated = React.useCallback(
		function()
			if FFlagBuildExperienceActionOutcomeTelemetry then
				ConfigurationActionTelemetry.sendClick(Action.Share, telemetryIds, Context.PublishSnackbar, {
					audience = tostring(audience),
				})
			end

			setTitle("")
			if audience == PrivacyType.FriendsOnly then
				setState("friends")
			elseif audience == PrivacyType.Public then
				onShare()
			end
		end,
		{
			audience,
			onShare,
			telemetryIds,
		}
	)

	local onCancel = React.useCallback(function()
		setState(nil)
	end, {})

	local callback = React.useCallback(
		function()
			if FFlagBuildExperienceActionOutcomeTelemetry then
				ConfigurationActionTelemetry.sendClick(Action.UpdateRating, telemetryIds, Context.PublishFooter)
			end
			openWebView(
				GameConfigurationActions.getExperienceQuestionnaireUrl(props.target.universeId),
				creatorHub,
				function()
					refreshPublishEligibility(props.target.universeId)
				end
			)
		end,
		{
			creatorHub,
			openWebView,
			props.target.universeId,
			telemetryIds,
		}
	)

	local callback2 = React.useCallback(
		function()
			if isLoading then
				return
			end
			local placeId = props.target.placeId
			if placeId == nil then
				return
			end

			local title
			local description
			local function selectVersionNotes(p)
				local draft = GetVersionInformationStore().getDraft()
				local placeVersion = if p ~= nil then p.placeVersions[1] else nil
				if draft ~= nil and draft.placeId == placeId then
					title = if draft.title ~= "" then draft.title else nil
					description = if draft.description ~= "" then draft.description else nil
				elseif placeVersion ~= nil then
					title = placeVersion.title
					description = placeVersion.description
				end
			end

			sendBuildExperienceEvent("PUBLISH_CLICK", {
				universeId = props.target.universeId,
				placeId = placeId,
				conversationId = props.target.sessionId,
			}, if FFlagBuildExperienceClickEventIds then { context = Context.PublishFooter } else nil)

			setIsLoading(true)
			onClose()
			local stage = Stage.SaveAndPublish
			local flag = false
			local function recordSuccessfulPublish(data) -- 1 equivalent call inferred from this helper
				if not isPublishedVersion(data) then -- inferred equivalent call
					return
				end

				GetAdUpsellEventStore(false).reportMenuPublish(
					props.target.universeId,
					props.target.sessionId,
					data.version,
					flag
				)
			end
			local function publish(p)
				stage = Stage.SaveAndPublish
				local v = p or signalState4

				if FFlagBuildAdUpsell then
					flag = true
				end
				return GameConfigurationActions.publishExperience({
					universeId = props.target.universeId,
					placeId = placeId,
					title = title,
					description = description,
					isActive = v ~= nil and v.isActive == true,
					audiences = buildPublicAudiences(if v then v.audiences else nil),
				})
			end
			local function startPublish() -- 1 equivalent call inferred from this helper
				if signalState6 == nil then
					return publish()
				end
				stage = Stage.RefreshEligibility
				return signalState6.refreshEligibility(props.target.universeId):andThen(function()
					if
						ContentMaturityUtils.isSealBroken(props.target.universeId)
						and ContentMaturityUtils.isContentUnrated(props.target.universeId)
					then
						return ExperienceGuidelines.getExperienceGuidelinesStore().refreshDetailedGuidelines(props.target.universeId)
							:andThen(
								function()
									return v
								end,
								function(errorMessage)
									Debug.log("warn", "build_experience content maturity refresh failed", {
										errorMessage = tostring(errorMessage),
										universeId = props.target.universeId,
									})
									return v
								end
							)
					end

					stage = Stage.RefreshSummary

					return signalState2.refreshSummary(props.target.universeId)
						:andThen(function(p)
							return publish(p)
						end)
				end)
			end

			local v4
			local draft = GetVersionInformationStore().getDraft()
			if draft ~= nil and draft.placeId == placeId then
				local draft2 = GetVersionInformationStore().getDraft()

				if draft2 ~= nil and draft2.placeId == placeId then
					if draft2.title == "" then
						title = nil
					else
						title = draft2.title
					end
					if draft2.description == "" then
						description = nil
					else
						description = draft2.description
					end
				end
				v4 = startPublish() -- inferred equivalent call
			else
				v4 = signalState.fetchPageHistory(placeId)
					:andThen(selectVersionNotes, function()
						local draft = GetVersionInformationStore().getDraft()

						if draft ~= nil and draft.placeId == placeId then
							title = if draft.title ~= "" then draft.title else nil
							description = if draft.description ~= "" then draft.description else nil
						end
					end)
					:andThen(startPublish)
			end

			v4:andThen(function(data)
				if data == v then
					if FFlagBuildExperienceActionOutcomeTelemetry then
						ConfigurationActionTelemetry.sendFailure(Action.Publish, telemetryIds, {
							reason = FailureReason.RatingRequired,
							stage = stage,
							error = nil,
						})
					end
					return
				elseif not isPublishedVersion(data) then -- inferred equivalent call
					error({
						errorMessage = "save_and_publish expected status=success and a non-empty version; "
							.. `got status={tostring(data.status)}, version={tostring(data.version)}`,
					})
				end

				local contentRatingRequested = FFlagBuildExperienceSuggestedContentRating
					and v2
					and data.contentRatingRequested == true
				if FFlagBuildExperienceActionOutcomeTelemetry then
					ConfigurationActionTelemetry.sendSuccess(Action.Publish, telemetryIds, nil, {
						version = tostring(data.version),
						ratingComing = tostring(contentRatingRequested),
						ratingRequested = tostring(data.contentRatingRequested == true),
					})
				end
				if FFlagBuildAdUpsell then
					recordSuccessfulPublish(data) -- inferred equivalent call
				end

				GetVersionInformationStore().clearDraft(placeId)
				signalState.fetchHistory(placeId)
				if FFlagBuildExperiencePlaytestCardPublishCta then
					signalState.fetchLiveVersion(placeId)
				end
				if contentRatingRequested then
					BuildContentRating.getBuildContentRatingStore(false).expectRating(props.target.universeId)
				end

				setTitle(
					if contentRatingRequested and suggestedRatingComing ~= nil then suggestedRatingComing else publishSuccess
				)
			end)
				:catch(function(err)
					local isTable = typeof(err) == "table"

					local isSetAudience = isTable
						and err.stage == GameConfigurationActions.PublishFailureStage.SetAudience

					local publishedVersion = isSetAudience and isPublishedVersion(err.publishResult) -- inferred equivalent call
					local v = if publishedVersion then publishAudienceError else publishError

					if isTable and err.responseCode == 16 then
						v = accountTooNewError
					end

					local contentRatingRequested = publishedVersion
						and FFlagBuildExperienceSuggestedContentRating
						and v2
						and err.publishResult.contentRatingRequested == true
					if publishedVersion then
						GetVersionInformationStore().clearDraft(placeId)
						signalState.fetchHistory(placeId)
						if FFlagBuildExperiencePlaytestCardPublishCta then
							signalState.fetchLiveVersion(placeId)
						end
						if contentRatingRequested then
							BuildContentRating.getBuildContentRatingStore(false).expectRating(props.target.universeId)
						end
					end
					local publishFailure = getPublishFailure(err, stage)
					Debug.log("warn", "build_experience publish failed", {
						errorMessage =
							if isTable and err.errorMessage ~= nil then tostring(err.errorMessage) else tostring(err),
						placeId = placeId,
						responseCode = if isTable then err.responseCode else nil,
						stage = publishFailure.stage,
						universeId = props.target.universeId,
					})
					if FFlagBuildExperienceActionOutcomeTelemetry then
						ConfigurationActionTelemetry.sendFailure(
							Action.Publish,
							telemetryIds,
							publishFailure,
							nil,
							if publishedVersion then {
								ratingComing = tostring(contentRatingRequested),
								ratingRequested = tostring(err.publishResult.contentRatingRequested == true),
							} else nil
						)
					end

					setTitle(v)
				end)
				:finally(function()
					setIsLoading(false)
				end)
		end,
		{
			if FFlagBuildAdUpsell then audience else nil,
			onClose,
			isLoading,
			signalState,
			props.target.placeId,
			props.target.sessionId,
			props.target.universeId,
			signalState6,
			signalState2,
			signalState4,
			accountTooNewError,
			publishAudienceError,
			publishError,
			publishSuccess,
			telemetryIds,
			suggestedRatingComing,
			v2,
		}
	)

	local text = `{props.testId}.actions`
	local v4 = not FFlagBuildCheckGamePermissions or gamePermissions.canPublish
	local ref = React.useRef(nil)
	local tokens = Foundation.Hooks.useTokens()
	local ref2 = useClosableFocusRoot({
		surfaceIdentifier = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum.PopUp,
		isOpen = title ~= "",
		onClose = onClose,
	})
	local isDirectional = Responsive.usePreferredInput() == Responsive.Input.Directional
	local snackbar = React.createElement(Snackbar_DEPRECATED, {
		LayoutOrder = 1,
		ref = ref2,
		title = title,
		action = if v3
			then {
				text = share,
				onActivated = onActivated,
			}
			else nil,

		onClose = if isDirectional then nil else onClose,
		testId = `{props.testId}.publish-snackbar`,
	})

	return React.createElement(View, {
		LayoutOrder = 3,

		tag = {
			["col gap-small size-full-0 auto-y"] = true,
			["bg-surface-0"] = not FFlagBuildPublishNavigationSheet,
		},
	}, {
		PublishSnackbar = React.createElement(Popover.Root, {
			isOpen = title ~= "",
			testId = `{props.testId}.publish-snackbar-popover`,
		}, {
			Anchor = React.createElement(Popover.Anchor, { anchorRef = ref }),
			Content = React.createElement(Popover.Content, {
				align = PopoverAlign.Center,
				backgroundStyle = tokens.Color.None,
				hasArrow = false,
				selectionGroup = false,
				side = PopoverSide.Top,
			}, { Snackbar = snackbar }),
		}),
		Actions = React.createElement(View, {
			LayoutOrder = 2,
			ref = ref,
			tag = "row gap-small size-full-0 auto-y padding-y-medium",
			testId = text,
		}, {
			Publish = React.createElement(Button, {
				text = if contentUnrated then updateRating else localizationPublish,
				size = InputSize.Medium,
				variant = ButtonVariant.Emphasis,
				fillBehavior = FillBehavior.Fill,
				isDisabled = props.target.placeId == nil or not v4,
				isLoading = isLoading,
				onActivated = if contentUnrated then callback else callback2,
				width = UDim.new(1, 0),
				LayoutOrder = 1,
				testId = `{text}-publish`,
			}),
			Preview = if props.showPreviewButton ~= false
				then React.createElement(PreviewButton, {
					target = props.target,
					actionsTestId = text,
					onPreview = props.onPreview,
					telemetryIds = telemetryIds,
				})
				else nil,
		}),
		FriendsOnlyShareDialog = if state == "friends" and audience == PrivacyType.FriendsOnly
			then React.createElement(FriendsOnlyShareDialog, {
				onCancel = onCancel,
				onShare = onShare,
			})
			else nil,
	})
end

return PublishFooter