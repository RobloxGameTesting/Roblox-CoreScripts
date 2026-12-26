local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Players = game:GetService("Players")

local BuilderIcons = require(parent.BuilderIcons)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local InputHandlers = require(parent.InputHandlers)
local Localization = require(parent.Localization)
local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local ReactUtils = require(parent.ReactUtils)
local SharedFlags = require(parent.SharedFlags)
local SignalsReact = require(parent.SignalsReact)
local Speaker = BuilderIcons.Icon.Speaker
local SpeakerSlash = BuilderIcons.Icon.SpeakerSlash
local ThreeDotsVertical = BuilderIcons.Icon.ThreeDotsVertical

local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local IconButton = Foundation.IconButton
local Menu = Foundation.Menu
local View = Foundation.View
local useFocusOnMount = FocusNavigationUtils.useFocusOnMount
local useFocusRoot = FocusNavigationUtils.useFocusRoot

local useLocalization = Localization.Hooks.useLocalization
local useToggleState = MomentsCommon.Hooks.useToggleState

local checkDebugAccess = require(Moments.Utils.checkDebugAccess)
local getPostFeedItemId = require(Moments.Utils.getPostFeedItemId)
local fireAnalyticsEvent = MomentsCommon.Analytics.fireAnalyticsEvent
local reportMomentsEngagement = MomentsCommon.Analytics.reportMomentsEngagement
local EventNames = MomentsCommon.Analytics.EventNames
local RecommendationSource = MomentsCommon.Analytics.RecommendationSource
local reportModalCovering = MomentsCommon.Media.reportModalCovering
local accountSettingsCovering = require(Moments.Components.Feed.accountSettingsCovering)
local GetMomentsCapabilities = MomentsCommon.Stores.GetMomentsCapabilities
local makeFeedActionFields = require(Moments.Analytics.makeFeedActionFields)
local makeRecommendationAttribution = require(Moments.Analytics.makeRecommendationAttribution)
local RecommendationContentType = require(Moments.Analytics.RecommendationContentType)
local reportMoment = require(Moments.Moderation.reportMoment)
local FeedContext = require(Moments.Components.Feed.FeedContext)
local useFeed = FeedContext.useFeed

local useMomentsSession = require(Moments.Stores.GetMomentsStore.MomentsSessionContext).useMomentsSession
local GetMomentsPreferencesStore = require(Moments.Stores.GetMomentsPreferencesStore)
local GetModeratedItemsStore = require(Moments.Stores.GetModeratedItemsStore)
local GetToastStore = require(Moments.Stores.GetToastStore)

local SignalActionType = require(Moments.Enums.SignalActionType)
local FFlagMomentsOptimisticProfilePending = SharedFlags.FFlagMomentsOptimisticProfilePending
local FFlagMomentsRenderAvatarPostsInFeed = SharedFlags.FFlagMomentsRenderAvatarPostsInFeed
local FFlagMomentsServeEDPVideos = SharedFlags.FFlagMomentsServeEDPVideos
local defineFastFlag = game:DefineFastFlag("MomentsUseSmallOverflowMenu", false)
local defineFastFlag2 = game:DefineFastFlag("MomentsReportButtonAnalytics", false)
local FFlagMomentsContextualMenuFocusNavigation = require(Moments.Flags.FFlagMomentsContextualMenuFocusNavigation)
local FFlagMomentsSearchInterface = require(Moments.Flags.FFlagMomentsSearchInterface)
local v = FFlagMomentsContextualMenuFocusNavigation or FFlagMomentsSearchInterface

local FFlagMomentsPersonalizedRecommendationsEntryPoint = require(Moments.Flags.FFlagMomentsPersonalizedRecommendationsEntryPoint)
local FFlagMomentsCreatorAnalytics = require(Moments.Flags.FFlagMomentsCreatorAnalytics)
local FFlagMomentsNotInterested = require(Moments.Flags.FFlagMomentsNotInterested)
local FFlagMomentsStatsDeepLink = SharedFlags.FFlagMomentsStatsDeepLink
local useStatsDeepLinkPostInsights = require(Moments.Components.PostInsights.useStatsDeepLinkPostInsights)
local getPostInsightsPageStore = require(Moments.Components.PostInsights.getPostInsightsPageStore)
local postInsightsStrings = require(Moments.Components.PostInsights.postInsightsStrings)
local PostInsightsCoachmark = require(Moments.Components.PostInsights.PostInsightsCoachmark)
local dismissPostInsightsCoachmark = require(Moments.Components.PostInsights.dismissPostInsightsCoachmark)
local FFlagMomentsOverflowButtonAnalytics = require(Moments.Flags.FFlagMomentsOverflowButtonAnalytics)
local GetFFlagMomentsCoachmarkPersistence = MomentsCommon.Flags.GetFFlagMomentsCoachmarkPersistence
local createMomentStore = require(Moments.Components.Feed.Items.Moment.createMomentStore)
local ReportMomentDialog = require(Moments.Components.Feed.ReportMomentDialog)
local IpReportConfirmationDialog = require(Moments.Components.Feed.IpReportConfirmationDialog)

local useMomentsHost = require(Moments.MomentsHostContext).useMomentsHost

local LocalPlayer = Players.LocalPlayer

local function isOwnMoment(moment): boolean -- 4 equivalent calls inferred from this helper
	return moment.creatorId == (if LocalPlayer then LocalPlayer.UserId else nil)
end

local options = {
	showDetails = "Feature.Moments.Action.ShowDetails",
	hideDetails = "Feature.Moments.Action.Hide",
	expand = "Feature.Moments.Action.Expand",
	minimize = "Feature.Moments.Action.Minimize",
	notInterested = "Feature.Moments.Action.NotInterested",
	report = "Feature.Moments.Action.Report",
	delete = "Feature.Moments.Action.Delete",
	reportSubmittedTitle = "Feature.Moments.Label.ReportSubmittedTitle",
	reportSubmittedBody = "Feature.Moments.Label.ReportSubmittedBody",
}

local v2 = table.freeze({ label = "Feature.AccountSettings.Heading.Tab.PersonalizedRecommendations" })

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local function useContextualMenuFocusNavigation(feed, enabled: boolean, isDisabled: boolean, disable)
	local v = FFlagMomentsContextualMenuFocusNavigation or feed.recommendationSource == RecommendationSource.Search
	local isFocusable = v and enabled
	local GuiService = game:GetService("GuiService")
	local focusGuiObject = ReactFocusNavigation.useFocusGuiObject()
	local registryEntry = FocusNavigationUtils.FocusNavigableSurfaceRegistry.useRegistryEntry(
		FocusNavigableSurfaceIdentifierEnum.ModerationOverlay
	)
	local registryEntry2 = FocusNavigationUtils.FocusNavigableSurfaceRegistry.useRegistryEntry(
		FocusNavigableSurfaceIdentifierEnum.CentralOverlay
	)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local flag = registryEntry2 ~= nil and (ref.current == nil or not ref.current:IsDescendantOf(registryEntry2))

	local callback = React.useCallback(function()
		local selectedCoreObject = GuiService.SelectedCoreObject
		local current = ref2.current
		local v = current ~= nil
			and selectedCoreObject ~= nil
			and (selectedCoreObject == current or selectedCoreObject:IsDescendantOf(current))
		disable()
		if v and ref.current ~= nil and not isDisabled then
			focusGuiObject(ref.current, false)
		end
	end, { GuiService, disable, focusGuiObject, isDisabled })

	local eventHandlers = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					callback()
					object:cancel()
				end),
			},
		}
	end, { callback })

	local focusRoot = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.ContextualMenu,
		isFocusable = isFocusable,
		isAutoFocusRoot = isFocusable and registryEntry == nil and not flag,
		shouldRestoreFocus = false,
		eventMap = eventMap,
		eventHandlers = eventHandlers,
	})
	local defaultFocusBehavior, v3 = ReactFocusNavigation.useDefaultFocusBehavior(focusRoot)
	local focusOnMount = useFocusOnMount(defaultFocusBehavior)
	local composedRef = ReactUtils.useComposedRef(v3, ref2)

	if not v then
		return nil, nil, nil, disable
	end
	return composedRef, focusOnMount, ref, callback
end

local function ContextualMenu(props)
	local localization = useLocalization(options)
	local analytics = ""
	if FFlagMomentsCreatorAnalytics then
		analytics = useLocalization(postInsightsStrings.MENU_KEYS).analytics
	end

	local label = ""
	if FFlagMomentsPersonalizedRecommendationsEntryPoint then
		label = useLocalization(v2).label
	end
	local feed = useFeed()
	local v3 = FFlagMomentsNotInterested and feed.setNotInterestedSheetOpen ~= nil

	local signalState
	if FFlagMomentsPersonalizedRecommendationsEntryPoint then
		signalState = SignalsReact.useSignalState(GetMomentsCapabilities(false).getCanShowPersonalizedRecommendationsEntryPoint)
	else
		signalState = false
	end

	local isAvatar = FFlagMomentsRenderAvatarPostsInFeed
		and props.moment.postAsset ~= nil
		and props.moment.postAsset.isAvatar == true
	local isEdpVideo = FFlagMomentsServeEDPVideos and props.moment.entityType == "edpVideo"

	local openMomentsFeedReport = useMomentsHost().openMomentsFeedReport
	local toggleState = useToggleState()
	local ref
	local ref2
	local ref3
	local disable = toggleState.disable
	if v then
		ref, ref2, ref3, disable = useContextualMenuFocusNavigation(
			feed,
			toggleState.enabled,
			props.isDisabled,
			toggleState.disable
		)
	end

	local isOpen, setIsOpen = React.useState(false)

	local toggleState2 = if FFlagMomentsNotInterested then useToggleState() else nil
	local enable = if toggleState2 ~= nil then toggleState2.enable else nil

	local onActivated = if FFlagMomentsNotInterested and enable ~= nil
		then React.useCallback(function()
			disable()
			enable()
		end, { disable, enable })
		else nil

	local state

	local callback
	local onCancel
	local onContinue

	if FFlagMomentsServeEDPVideos then
		local setState
		state, setState = React.useState(false)

		local ref4 = React.useRef(nil)

		callback = React.useCallback(function(current)
			ref4.current = current
			setState(true)
		end, {})

		onCancel = React.useCallback(function()
			ref4.current = nil
			setState(false)
		end, {})

		local onCancel2 = onCancel

		onContinue = React.useCallback(function()
			local current = ref4.current
			onCancel2()
			if current then
				current()
			end
		end, { onCancel2 })
	end

	local state2, setState = React.useState(false)
	local reportCode, setReportCode = React.useState("------")

	local onActivated2 = React.useCallback(
		function()
			if toggleState.enabled then
				disable()
			else
				toggleState.enable()

				if FFlagMomentsOverflowButtonAnalytics then
					local recommendationMetadata = props.moment.recommendationMetadata
					local feedActionFields = makeFeedActionFields(
						props.moment.momentId,
						if recommendationMetadata ~= nil then recommendationMetadata.feedItemId else nil,
						if recommendationMetadata ~= nil then recommendationMetadata.tracingId else nil,
						"overflow"
					)
					if feedActionFields ~= nil then
						feedActionFields.isOwnMoment = tostring(isOwnMoment(props.moment)) -- inferred equivalent call
						fireAnalyticsEvent(EventNames.FeedOverflowButtonPressed, feedActionFields)
					end
				end
			end
		end,
		{
			toggleState.enabled,
			toggleState.enable,
			disable,
			if FFlagMomentsOverflowButtonAnalytics then props.moment else false,
		}
	)

	local momentsSession = useMomentsSession()
	local momentsPreferencesStore = GetMomentsPreferencesStore(false)
	local moderatedItemsStore = GetModeratedItemsStore(false)
	local toastStore = GetToastStore(false)

	local signalState2 = SignalsReact.useSignalState(momentsSession.getHideDetails)
	local signalState3 = SignalsReact.useSignalState(momentsPreferencesStore.getMinimized)

	local onActivated3 = React.useCallback(function()
		disable()
		momentsSession.toggleFeedDetailVisibility()
		fireAnalyticsEvent(EventNames.FeedHideDetailsButtonPressed, {
			momentId = props.moment.momentId,
		})
	end, { props.moment, disable, momentsSession.toggleFeedDetailVisibility })

	local onActivated4 = React.useCallback(function()
		disable()
		momentsPreferencesStore.toggleFeedScaleType()
		fireAnalyticsEvent(EventNames.FeedMinimizeButtonPressed, {
			momentId = props.moment.momentId,
		})
	end, { props.moment, disable, momentsPreferencesStore.toggleFeedScaleType })

	local onActivated5 = React.useCallback(function()
		if checkDebugAccess() then
			momentsPreferencesStore.toggleFeedDebugMode()
		end
		disable()
	end, { disable, momentsPreferencesStore.toggleFeedDebugMode })

	local onSubmitReport = React.useCallback(
		function(p: string?, flag: boolean?, flag2: boolean?)
			if not props.moment then
				return nil
			end

			local success = true
			local result = true
			local v
			if not flag2 then
				success, result, v = pcall(function()
					return reportMoment(props.moment.recommendationMetadata.feedItemId, p):await()
				end)
			end

			local recommendationMetadata = props.moment.recommendationMetadata
			local recommendationAttribution = makeRecommendationAttribution(
				recommendationMetadata,
				nil,
				props.contentType
			)
			if recommendationAttribution then
				local success2, result2 = pcall(function()
					feed.logAction(SignalActionType.Report, recommendationAttribution, {})
				end)
				if not success2 then
					warn("Failed to log action event", result2)
				end
			end

			local feedActionFields = makeFeedActionFields(
				props.moment.momentId,
				recommendationMetadata and recommendationMetadata.feedItemId,
				recommendationMetadata and recommendationMetadata.tracingId,
				"report"
			)
			if feedActionFields then
				fireAnalyticsEvent(EventNames.FeedAbuseReported, feedActionFields)
			end

			if not flag then
				moderatedItemsStore.markReported(props.moment.momentId)
				feed.removeCurrentItem()

				toastStore.triggerToast({
					title = localization.reportSubmittedTitle,
					text = localization.reportSubmittedBody,
				})
			end

			if success and result and type(v) == "table" then
				return v.reportCode
			end
			return nil
		end,
		{
			props.moment,
			feed.logAction,
			feed.removeCurrentItem,
			moderatedItemsStore.markReported,
			toastStore.triggerToast,
			localization,
		}
	)

	local onActivated6 = React.useCallback(
		function()
			disable()
			if defineFastFlag2 then
				reportMomentsEngagement("report_click")
			end
			local postFeedItemId = getPostFeedItemId(props.moment)

			local feedItemId
			if FFlagMomentsServeEDPVideos and isEdpVideo then
				feedItemId = props.moment.recommendationMetadata.feedItemId
			else
				feedItemId = postFeedItemId
			end

			if feedItemId and openMomentsFeedReport then
				reportModalCovering.setCovering(true)
				openMomentsFeedReport({
					feedItemId = feedItemId,
					momentId = props.moment.momentId,
					universeId = if FFlagMomentsServeEDPVideos then props.moment.metadata.universeId or 0 else nil,

					onSubmit = function()
						onSubmitReport(nil, false, true)
					end,
					onClose = function()
						reportModalCovering.setCovering(false)
					end,

					onIpReportCode = function(code)
						onSubmitReport(nil, true, true)
						setReportCode(if code and code ~= "" then code else "------")
						setState(true)
					end,
					isEdpVideo = if FFlagMomentsServeEDPVideos then isEdpVideo else nil,
					onEdpVideoIpReport = if FFlagMomentsServeEDPVideos then callback else nil,
				})
			else
				if FFlagMomentsServeEDPVideos and isEdpVideo then
					return
				end

				setIsOpen(true)
			end
		end,
		{
			disable,
			onSubmitReport,
			openMomentsFeedReport,
			if FFlagMomentsServeEDPVideos then callback else nil,
			props.moment,
			if FFlagMomentsServeEDPVideos then isEdpVideo else false,
		}
	)

	local onClose = React.useCallback(function()
		setIsOpen(false)
	end, {})

	local onClose2 = React.useCallback(function()
		if setState then
			setState(false)
		end
	end, {})

	local onActivated7 = React.useCallback(function()
		disable()

		momentsSession.requestDeletion(
			props.moment.momentId,
			props.moment.recommendationMetadata and props.moment.recommendationMetadata.feedItemId,
			if props.moment.recommendationMetadata then props.moment.recommendationMetadata.tracingId else nil
		)
	end, { props.moment, disable, momentsSession.requestDeletion })

	local onActivated8
	if FFlagMomentsCreatorAnalytics then
		onActivated8 = React.useCallback(
			function()
				disable()

				local recommendationMetadata = props.moment.recommendationMetadata
				local feedActionFields = makeFeedActionFields(
					props.moment.momentId,
					if recommendationMetadata ~= nil then recommendationMetadata.feedItemId else nil,
					if recommendationMetadata ~= nil then recommendationMetadata.tracingId else nil,
					"analytics"
				)
				if feedActionFields ~= nil then
					fireAnalyticsEvent(EventNames.FeedAnalyticsButtonPressed, feedActionFields)
				end
				if GetFFlagMomentsCoachmarkPersistence() then
					dismissPostInsightsCoachmark()
				end
				if props.momentStore ~= nil then
					getPostInsightsPageStore(false).open({ moment = props.moment, momentStore = props.momentStore })
				end
			end,
			{
				props.moment,
				props.momentStore or false,
				disable,
			}
		)
	end

	if FFlagMomentsStatsDeepLink then
		useStatsDeepLinkPostInsights(
			props.moment,
			props.momentStore,
			FFlagMomentsCreatorAnalytics
				and props.momentStore ~= nil
				and isOwnMoment(props.moment) -- inferred equivalent call
				and feed.recommendationSource == RecommendationSource.Profile
				and feed.isPlaybackActive
		)
	end

	local onActivated9 = if FFlagMomentsPersonalizedRecommendationsEntryPoint
		then React.useCallback(function()
			disable()
			local recommendationMetadata = props.moment.recommendationMetadata
			local feedActionFields = makeFeedActionFields(
				props.moment.momentId,
				if recommendationMetadata ~= nil then recommendationMetadata.feedItemId else nil,
				if recommendationMetadata ~= nil then recommendationMetadata.tracingId else nil,
				"personalized_recommendations"
			)
			if feedActionFields ~= nil then
				fireAnalyticsEvent(EventNames.FeedPersonalizedRecommendationsButtonPressed, feedActionFields)
			end

			local AccountSettingsEntryPoints = require(parent.AccountSettingsEntryPoints)
			AccountSettingsEntryPoints.openAccountSettings(
				AccountSettingsEntryPoints.Page.PersonalizedRecommendations,
				{
					surfaceKey = "Client_Moments_Feed",
					onClosed = function()
						accountSettingsCovering.setCovering(false)
					end,
				}
			)

			accountSettingsCovering.setCovering(true)
		end, { props.moment, disable })
		else nil

	local callback2 = React.useCallback(
		function()
			if props.isDisabled then
				return
			end
			props.playbackVolume.toggle()
		end,
		{
			props.isDisabled,
			props.playbackVolume,
		}
	)

	local callback3 = React.useCallback(
		function()
			if props.isDisabled then
				return
			end
			fireAnalyticsEvent(
				if props.playbackVolume.isMuted then EventNames.FeedUnmuteButtonPressed else EventNames.FeedMuteButtonPressed,
				{ momentId = props.moment.momentId }
			)
			props.playbackVolume.toggle()
		end,
		{
			props.isDisabled,
			props.playbackVolume,
			props.moment,
		}
	)

	local onActivated10 = if props.isFeedMuteButtonAnalyticsEnabled then callback3 else callback2

	local isTrending = FFlagMomentsPersonalizedRecommendationsEntryPoint
		and signalState
		and feed.recommendationSource == RecommendationSource.Trending

	local items = React.useMemo(
		function()
			local items = {
				{
					id = "details",
					icon = signalState2 and "icons/actions/viewOn" or "icons/actions/viewOff",
					ref = ref2,
					text = if signalState2 then localization.showDetails else localization.hideDetails,
					onActivated = onActivated3,
				},
			}
			if not isAvatar then
				table.insert(items, {
					id = "minimize",
					icon = signalState3 and "icons/actions/previewExpand" or "icons/actions/previewShrink",
					text = if signalState3 then localization.expand else localization.minimize,
					onActivated = onActivated4,
				})
			end

			local flag = props.moment.recommendationMetadata ~= nil
				and props.moment.recommendationMetadata.feedItemId ~= nil
				and props.moment.recommendationMetadata.feedItemId ~= ""

			if FFlagMomentsNotInterested and v3 and flag and not isOwnMoment(props.moment) and onActivated ~= nil then -- inferred equivalent call
				table.insert(items, {
					id = "notInterested",
					icon = Foundation.Enums.IconName.ThumbDown,
					text = localization.notInterested,
					onActivated = onActivated,
				})
			end

			if
				FFlagMomentsServeEDPVideos and isEdpVideo
				or props.moment.creatorId ~= (if LocalPlayer then LocalPlayer.UserId else nil) and flag
			then
				table.insert(items, {
					id = "reportAbuse",
					icon = Foundation.Enums.IconName.Flag,
					text = localization.report,
					onActivated = onActivated6,
				})
			elseif flag and (not FFlagMomentsOptimisticProfilePending or props.moment.status ~= "Pending") then
				table.insert(items, {
					id = "delete",
					icon = "icons/actions/delete",
					text = localization.delete,
					onActivated = onActivated7,
				})
			end

			if
				FFlagMomentsCreatorAnalytics
				and props.momentStore ~= nil
				and isOwnMoment(props.moment) -- inferred equivalent call
				and feed.recommendationSource == RecommendationSource.Profile
			then
				table.insert(items, {
					id = "postInsights",
					icon = Foundation.Enums.IconName.ChartThreeVerticalBars,
					text = analytics,
					onActivated = onActivated8,
				})
			end

			if checkDebugAccess() then
				table.insert(items, {
					id = "debug",
					icon = "icons/logo/block",
					text = "Toggle Debug Mode",
					onActivated = onActivated5,
				})
			end

			if isTrending and onActivated9 ~= nil then
				local v = {
					id = "personalizedRecommendations",
					icon = Foundation.Enums.IconName.Gear,
					text = label,
					onActivated = onActivated9,
				}
				return { { items = items }, { items = { v } } }
			end

			return items
		end,
		{
			props.moment,
			signalState2,
			signalState3,
			isAvatar,
			localization,
			onActivated5,
			onActivated3,
			onActivated4,
			onActivated6,
			onActivated7,
			if FFlagMomentsServeEDPVideos then isEdpVideo else false,
			FFlagMomentsCreatorAnalytics and props.momentStore or false,
			FFlagMomentsCreatorAnalytics and onActivated8 or false,
			if FFlagMomentsCreatorAnalytics then analytics else false,
			isTrending,
			onActivated9 or false,
			label,
			ref2 or false,
			FFlagMomentsNotInterested and onActivated or false,
			v3,
			if FFlagMomentsSearchInterface then feed.recommendationSource or false else nil,
		}
	)

	local contextMenuPopover = React.createElement(Menu, {
		align = Foundation.Enums.PopoverAlign.End,
		isOpen = toggleState.enabled,
		items = items,
		onPressedOutside = toggleState.disable,
		ref = ref,
		side = Foundation.Enums.PopoverSide.Left,
		size = if defineFastFlag then Foundation.Enums.InputSize.Small else nil,
	}, {
		ContextualMenuButton = React.createElement(IconButton, {
			icon = ThreeDotsVertical,
			isDisabled = props.isDisabled,
			onActivated = onActivated2,
			ref = ref3,
			size = Foundation.Enums.InputSize.Large,
			testId = "FeedContextualMenuButton",
		}),
	})

	if
		FFlagMomentsCreatorAnalytics
		and GetFFlagMomentsCoachmarkPersistence()
		and props.momentStore ~= nil
		and props.moment.creatorId == (if LocalPlayer then LocalPlayer.UserId else nil)
	then
		contextMenuPopover = React.createElement(PostInsightsCoachmark, {
			moment = props.moment,
			momentStore = props.momentStore,
			isDisabled = props.isDisabled,
			isMenuOpen = toggleState.enabled,
		}, contextMenuPopover)
	end

	local reportDialog = React.createElement(ReportMomentDialog, {
		isOpen = isOpen,
		onClose = onClose,
		onSubmitReport = onSubmitReport,
	})

	local ipConfirmationDialog
	if state2 then
		ipConfirmationDialog = React.createElement(IpReportConfirmationDialog, {
			reportCode = reportCode,
			onClose = onClose2,
		})
	end

	local edpVideoIpReportDialog
	if FFlagMomentsServeEDPVideos and state then
		edpVideoIpReportDialog = React.createElement(require(Moments.Components.Feed.EdpVideoIpReportDialog), {
			onCancel = onCancel,
			onContinue = onContinue,
		})
	end

	local notInterestedSheet
	if FFlagMomentsNotInterested and v3 and toggleState2 ~= nil and toggleState2.enabled then
		notInterestedSheet = React.createElement(require(script.Parent.NotInterestedSheet), {
			moment = props.moment,
			contentType = props.contentType,
			onClose = toggleState2.disable,
		})
	end

	if not props.isFeedMuteEnabled then
		return React.createElement(View, {
			LayoutOrder = props.layoutOrder,
			tag = "col align-x-center auto-xy",
		}, {
			ContextMenuPopover = contextMenuPopover,
			ReportDialog = reportDialog,
			IpConfirmationDialog = ipConfirmationDialog,
			EdpVideoIpReportDialog = edpVideoIpReportDialog,
			NotInterestedSheet = notInterestedSheet,
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "col align-x-right auto-xy",
	}, {
		MuteAndMenuRow = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "row align-x-right align-y-center gap-xsmall auto-xy" },
			{
				FeedMuteButton = React.createElement(IconButton, {
					icon = if props.playbackVolume.isMuted then SpeakerSlash else Speaker,
					isDisabled = props.isDisabled,
					onActivated = onActivated10,
					size = Foundation.Enums.InputSize.Medium,
					testId = "FeedMuteButton",
				}),
				ContextMenuPopover = contextMenuPopover,
			}
		),
		ReportDialog = reportDialog,
		IpConfirmationDialog = ipConfirmationDialog,
		EdpVideoIpReportDialog = edpVideoIpReportDialog,
		NotInterestedSheet = notInterestedSheet,
	})
end

return ContextualMenu