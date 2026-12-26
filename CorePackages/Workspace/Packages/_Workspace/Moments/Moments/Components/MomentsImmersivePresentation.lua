local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Navigation = require(parent.Navigation)
local RoactNavigation = require(parent.RoactNavigation)
local SharedFlags = require(parent.SharedFlags)
local SignalsReact = require(parent.SignalsReact)

local MomentsCommon = require(parent.MomentsCommon)
local isStudio = require(parent.MomentsCommon.isStudio)
local Constants = require(Moments.Constants)
local ImmersiveFeedKind = Constants.ImmersiveFeedKind

local MomentsHostShell = require(Moments.Components.MomentsHostShell)
local MomentsHostContext = require(Moments.MomentsHostContext)
local MomentsFeedSurface = require(Moments.Components.MomentsFeedSurface)
local MomentsBackHeader = require(Moments.Components.MomentsBackHeader)
local CreationFlowScreen = require(parent.MomentsCreation).CreationFlowScreen
local FTUXEducationScreen = require(Moments.Components.FTUXEducationScreen)
local Feed = require(Moments.Components.Feed)
local MomentPushedFeedSafeAreaContext = require(Moments.Components.Feed.Items.Moment.MomentPushedFeedSafeAreaContext)
local createMomentsStore = require(Moments.Stores.GetMomentsStore.createMomentsStore)
local createMomentsFeedSource = require(Moments.Stores.GetMomentsStore.createMomentsFeedSource)
local GetDeepLinkStore = require(Moments.Stores.GetDeepLinkStore)
local createUserMomentsFeedSource = require(Moments.Stores.GetMomentsStore.createUserMomentsFeedSource)
local GetMomentsPreferencesStore = require(Moments.Stores.GetMomentsPreferencesStore)
local useCreationEntry = require(Moments.Hooks.useCreationEntry)
local useUploadHost = require(Moments.Hooks.useUploadHost)
local logCreateIntent = require(Moments.Analytics.logCreateIntent)
local logMomentsLayerExposure = MomentsCommon.Utils.logMomentsLayerExposure
local FFlagMomentsCreateAvatarPosts = SharedFlags.FFlagMomentsCreateAvatarPosts
local FFlagMomentsFlushDwellBeforeNavigation = require(Moments.Flags.FFlagMomentsFlushDwellBeforeNavigation)
local NavigationDestinationType = require(Moments.Enums.NavigationDestinationType)
local MomentsFeedType = require(Moments.Enums.MomentsFeedType)
local FFlagMomentsNavigationEvent = require(Moments.Flags.FFlagMomentsNavigationEvent)

local FFlagMomentsPersonalizedRecommendationsEntryPoint = require(Moments.Flags.FFlagMomentsPersonalizedRecommendationsEntryPoint)
local defineFastFlag = game:DefineFastFlag("MomentsImmersiveNavigationMenu", false)
local FFlagMomentsRenderAvatarPostsInFeed = SharedFlags.FFlagMomentsRenderAvatarPostsInFeed
local GetFFlagArgusStudioMockFeed = require(Moments.Flags.GetFFlagArgusStudioMockFeed)
local createSignalTracker = require(Moments.SignalTracker).createSignalTracker

local View = Foundation.View

local useNavigationFocus = Navigation.useNavigationFocus
local useNavigation = Navigation.useNavigation
local useSignalState = SignalsReact.useSignalState
local FFlagEnableArgus = SharedFlags.FFlagEnableArgus
local FFlagMomentsOptimisticProfilePending = SharedFlags.FFlagMomentsOptimisticProfilePending
local FFlagMomentsStatsDeepLink = SharedFlags.FFlagMomentsStatsDeepLink
local FFlagMomentsAvatarLookTryOn = SharedFlags.FFlagMomentsAvatarLookTryOn

local Analytics = MomentsCommon.Analytics
local EventNames = Analytics.EventNames
local FunnelEventNames = Analytics.FunnelEventNames
local fireAnalyticsEvent = Analytics.fireAnalyticsEvent
local feedPlaybackSuspension = MomentsCommon.Media.feedPlaybackSuspension
local reportModalCovering = MomentsCommon.Media.reportModalCovering
local accountSettingsCovering = require(Moments.Components.Feed.accountSettingsCovering)
local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useMomentsGating = MomentsCommon.Hooks.useMomentsGating

local createRecommendationTelemetry = Feed.createRecommendationTelemetry
local createMockFeedSource = Feed.createMockFeedSource

local function PushedFeedSafeAreaProvider(props)
	local deviceInsets = useDeviceInsets()

	return React.createElement(MomentPushedFeedSafeAreaContext.Context.Provider, {
		value = deviceInsets,
	}, {
		Content = props.children,
	})
end

local function MomentsImmersivePresentation(props)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	if ref2.current == nil then
		ref2.current = createMomentsStore()
	end
	local current = ref2.current

	local ref3 = React.useRef(nil)
	if ref3.current == nil and FFlagEnableArgus then
		ref3.current = createSignalTracker()
	end
	local refCurrent = ref3.current

	local feedKind = props.feedKind
	local targetUserId = props.targetUserId
	local initialIndex = props.initialIndex
	local initialMomentId = if FFlagMomentsOptimisticProfilePending then props.initialMomentId else nil

	local creationEntry = useCreationEntry({ manageTabBarVisibility = false })

	local host = useUploadHost({
		onExit = creationEntry.onExitCreation,
		captureSource = creationEntry.captureSource,
	})

	local onCreatePressed = if creationEntry ~= nil then creationEntry.onCreatePressed else nil
	local callback = React.useCallback(function()
		if onCreatePressed ~= nil then
			logCreateIntent(FunnelEventNames.CreationIntentSource.TopBar)
			onCreatePressed()
		end
	end, { onCreatePressed })

	local isCreationEnabled = useMomentsGating().isCreationEnabled
	local v = feedKind == ImmersiveFeedKind.Trending and isCreationEnabled
	local isCreating = v and creationEntry ~= nil and creationEntry.isCreating
	local showFtux = v and creationEntry ~= nil and creationEntry.showFtux

	local deepLinkedMomentId = props.deepLinkedMomentId
	local deepLinkedMomentTargetIdType = props.deepLinkedMomentTargetIdType
	local ref4 = React.useRef(nil)
	if deepLinkedMomentId ~= nil then
		local current2 = `{deepLinkedMomentId}:{tostring(deepLinkedMomentTargetIdType)}`
		if ref4.current ~= current2 then
			local deepLinkStore = GetDeepLinkStore()
			deepLinkStore.setDeepLinkedMoment(deepLinkedMomentId, deepLinkedMomentTargetIdType)
			ref4.current = current2
		end
	end

	local statsFeedItemId =
		if FFlagMomentsStatsDeepLink and feedKind == ImmersiveFeedKind.User then props.statsFeedItemId else nil

	local ref5 = if FFlagMomentsStatsDeepLink then React.useRef(nil) else nil
	if ref5 ~= nil then
		ref5.current = props.onStatsMomentUnavailable
	end
	if FFlagMomentsStatsDeepLink then
		React.useEffect(function()
			if statsFeedItemId == nil then
				return nil
			end
			local deepLinkStore = GetDeepLinkStore()
			deepLinkStore.setPendingStatsFeedItemId(statsFeedItemId)
			return function()
				if deepLinkStore.getPendingStatsFeedItemId(false) == statsFeedItemId then
					deepLinkStore.setPendingStatsFeedItemId(nil)
				end
			end
		end, { statsFeedItemId })
	end

	local onStatsTargetUnavailable = if statsFeedItemId ~= nil
		then function()
			GetDeepLinkStore().setPendingStatsFeedItemId(nil)
			local current = if ref5 ~= nil then ref5.current else nil

			if current ~= nil then
				current()
			end
		end
		else nil

	local statsFeedItemIds = { feedKind, targetUserId, initialIndex, initialMomentId, current, refCurrent }
	if FFlagMomentsStatsDeepLink then
		table.insert(statsFeedItemIds, statsFeedItemId or false)
	end

	local source = React.useMemo(function()
		if feedKind == ImmersiveFeedKind.User then
			return createUserMomentsFeedSource(targetUserId or 0, {
				initialIndex = initialIndex,
				initialMomentId = initialMomentId,
				statsFeedItemId = statsFeedItemId,
				onStatsTargetUnavailable = onStatsTargetUnavailable,
			})
		end
		if isStudio() and GetFFlagArgusStudioMockFeed() then
			return createMockFeedSource()
		end
		return createMomentsFeedSource(current.getMomentsSessionId, { signalTracker = refCurrent })
	end, statsFeedItemIds)

	local recommendationTelemetry = React.useMemo(function()
		if feedKind ~= ImmersiveFeedKind.Trending or not FFlagEnableArgus then
			return nil
		end
		return createRecommendationTelemetry({
			getMomentsSessionId = current.getMomentsSessionId,
			signalTracker = refCurrent,
			feedType = MomentsFeedType.Trending,
		})
	end, { feedKind, current, refCurrent })

	local sessionSource = props.sessionSource
	React.useEffect(function()
		current.setSessionSource(sessionSource)

		if require(Moments.Flags.FFlagMomentsCTAIxpEnabled) then
			logMomentsLayerExposure(require(Moments.Flags.FStringMomentsCTAIxpLayer))
		end
		if require(Moments.Flags.FFlagMomentsCreatorAttributionIxpEnabled) then
			logMomentsLayerExposure(require(Moments.Flags.FStringMomentsCreatorAttributionIxpLayer))
		end
		if require(Moments.Flags.FFlagMomentsFeedIxpEnabled) then
			logMomentsLayerExposure(require(Moments.Flags.FStringMomentsFeedIxpLayer))
		end
		if require(Moments.Flags.FFlagMomentsReactionsIxpEnabled) then
			logMomentsLayerExposure(require(Moments.Flags.FStringMomentsReactionsIxpLayer))
		end

		fireAnalyticsEvent(EventNames.TapMomentsTab, {
			moments_session_id = current.getMomentsSessionId(false),
			source = sessionSource,
		})

		Analytics.reportMomentsSessionStarted(sessionSource)
		local momentsSessionHeartbeat = Analytics.createMomentsSessionHeartbeat()
		if momentsSessionHeartbeat ~= nil then
			momentsSessionHeartbeat.start(sessionSource)
		end

		return function()
			if momentsSessionHeartbeat ~= nil then
				momentsSessionHeartbeat.stop()
			end
			local elapsed = os.clock() - current.getSessionStartTime(false)

			fireAnalyticsEvent(EventNames.MomentsSessionEnded, {
				moments_session_id = current.getMomentsSessionId(false),
				source = sessionSource,
				duration_seconds = tostring(math.floor(elapsed)),
			})
			Analytics.reportMomentsSessionEnded(sessionSource)
		end
	end, { sessionSource, current })

	local navigationFocus = useNavigationFocus()

	local signalState = useSignalState(feedPlaybackSuspension.getSuspended)
	local signalState2 = useSignalState(GetMomentsPreferencesStore(false).getIsTeleporting)

	local signalState3 = useSignalState(reportModalCovering.getCovering)
	local signalState4 = false
	if FFlagMomentsPersonalizedRecommendationsEntryPoint then
		signalState4 = useSignalState(accountSettingsCovering.getCovering)
	end

	local playbackActive = navigationFocus
		and not signalState
		and not signalState2
		and not signalState3
		and not isCreating
		and not signalState4

	local callback2 = React.useCallback(function(p)
		local current = ref.current
		if current ~= nil then
			current.flushView(p)
		end
	end, {})

	local v2 = if FFlagMomentsCreateAvatarPosts
		then React.useCallback(function()
			logCreateIntent(FunnelEventNames.CreationIntentSource.TopBar)
			if FFlagMomentsNavigationEvent then
				callback2(NavigationDestinationType.Create)
			end
			if props.openAvatarMomentsCreation ~= nil then
				props.openAvatarMomentsCreation()
			end
		end, { callback2, props.openAvatarMomentsCreation })
		else nil

	local v3 = if FFlagMomentsCreateAvatarPosts and props.openAvatarMomentsCreation ~= nil then v2 else nil

	local callback3 = React.useCallback(function(p)
		local current = ref.current
		if current ~= nil then
			current.refresh(p)
		end
	end, {})

	local navigation
	if FFlagMomentsFlushDwellBeforeNavigation then
		navigation = useNavigation()
	end
	React.useEffect(function()
		if not FFlagMomentsFlushDwellBeforeNavigation or navigation == nil or navigation.addListener == nil then
			return nil
		end

		local listener = navigation.addListener(RoactNavigation.Events.WillBlur, function()
			callback2()
		end)
		return function()
			listener.remove()
		end
	end, { navigation, callback2 })

	local onBack = props.onBack
	local onBack2 = React.useCallback(function()
		if FFlagMomentsFlushDwellBeforeNavigation then
			callback2(if FFlagMomentsNavigationEvent then NavigationDestinationType.Exit else nil)
		end
		onBack()
	end, { onBack, callback2 })
	local callback4 = React.useCallback(function()
		fireAnalyticsEvent(EventNames.FeedHomeButtonPressed)
		callback3(if FFlagMomentsNavigationEvent then NavigationDestinationType.Trending else nil)
	end, { callback3 })
	local openOwnMoments = props.openOwnMoments
	local callback5 = React.useCallback(function()
		fireAnalyticsEvent(EventNames.MyCreationButtonPressed)
		if openOwnMoments ~= nil then
			if FFlagMomentsFlushDwellBeforeNavigation then
				callback2(if FFlagMomentsNavigationEvent then NavigationDestinationType.MyMoments else nil)
			end
			openOwnMoments()
		end
	end, { openOwnMoments, callback2 })
	local isTrending = defineFastFlag and feedKind == ImmersiveFeedKind.Trending
	local header = React.useMemo(
		function()
			return React.createElement(MomentsBackHeader, {
				onBack = onBack2,
				onCreatePressed = if v then callback else nil,
				onCreateAvatarMomentPressed = if FFlagMomentsCreateAvatarPosts then v3 else nil,

				onNavigateToTrending = if isTrending then callback4 else nil,
				onNavigateToMyMoments = if isTrending then callback5 else nil,
			})
		end,
		{
			onBack2,
			v,
			callback,
			if FFlagMomentsCreateAvatarPosts then v3 else nil,
			isTrending,
			callback4,
			callback5,
		}
	)

	local inactiveDestination
	if FFlagMomentsNavigationEvent then
		if isCreating then
			inactiveDestination = NavigationDestinationType.Create
		elseif signalState3 then
			inactiveDestination = NavigationDestinationType.Report
		else
			inactiveDestination = nil
		end
	end
	local children = React.createElement(MomentsFeedSurface, {
		source = source,
		telemetry = recommendationTelemetry,
		inactiveDestination = inactiveDestination,
		active = navigationFocus and not signalState3 and not isCreating and not signalState4,
		playbackActive = playbackActive,
		initialIndex = initialIndex,
		header = header,
		controllerRef = ref,
	})
	local feed = React.createElement(PushedFeedSafeAreaProvider, nil, children)
	local children2 = feed
	if v then
		children2 = React.createElement(View, {
			backgroundStyle = if FFlagMomentsRenderAvatarPostsInFeed then { Transparency = 1 } else nil,

			tag = {
				["size-full"] = FFlagMomentsRenderAvatarPostsInFeed,
				["size-full bg-surface-0"] = not FFlagMomentsRenderAvatarPostsInFeed,
			},
		}, {
			Feed = feed,
			CreationFlowOverlay = if isCreating
				then React.createElement(View, {
					tag = "size-full",
					ZIndex = Constants.DisplayOrder.Modals,
				}, {
					Screen = React.createElement(CreationFlowScreen, { host = host }),
				})
				else nil,

			FtuxOverlay = if showFtux
				then React.createElement(View, {
					tag = "size-full",
					ZIndex = Constants.DisplayOrder.Modals,
				}, {
					Screen = React.createElement(FTUXEducationScreen, {
						onClose = creationEntry.onExitFtux,
					}),
				})
				else nil,
		})
	end

	return React.createElement(MomentsHostShell, {
		sessionStore = current,
		openProfile = props.openProfile,
		openOwnMoments = props.openOwnMoments,
		openMomentsFeedReport = props.openMomentsFeedReport,
		openAvatarLookTryOn = if FFlagMomentsAvatarLookTryOn then props.openAvatarLookTryOn else nil,
		openMomentCommentReport = props.openMomentCommentReport,
		openBlockUser = props.openBlockUser,
	}, children2)
end

return React.memo(MomentsImmersivePresentation)