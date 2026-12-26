local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local AppNavBar = require(parent.AppNavBar)
local AppPage = require(parent.RobloxAppEnums).AppPage
local RobloxAppEvents = require(parent.RobloxAppEvents)
local RoactNavigation = require(parent.RoactNavigation)
local Navigation = require(parent.Navigation)
local useNavigationFocus = Navigation.useNavigationFocus

local View = Foundation.View
local FFlagMomentsSearchInterface = require(Moments.Flags.FFlagMomentsSearchInterface)
local useMomentsSearchSession = require(Moments.Components.MomentSearch.useMomentsSearchSession)

local fn = if FFlagMomentsSearchInterface
	then useMomentsSearchSession
	else function()
		return {
			isOpen = false,
			onSearch = nil,
			onClose = function() end,
			provider = nil,
		}
	end

local TopBar = require(Moments.Components.TopBar)
local MomentsFeedSurface = require(Moments.Components.MomentsFeedSurface)
local Feed = require(Moments.Components.Feed)

local CreationFlowScreen = require(parent.MomentsCreation).CreationFlowScreen
local FTUXEducationScreen = require(Moments.Components.FTUXEducationScreen)
local useMomentsHost = require(Moments.MomentsHostContext).useMomentsHost
local Constants = require(Moments.Constants)
local useScreenBottomInset = require(Moments.Hooks.useScreenBottomInset)
local useFeedPlaybackActive = require(Moments.Hooks.useFeedPlaybackActive)
local useMomentsTabIsVisible = require(Moments.Hooks.useMomentsTabIsVisible)
local GetMomentsPreferencesStore = require(Moments.Stores.GetMomentsPreferencesStore)
local NavigationDestinationType = require(Moments.Enums.NavigationDestinationType)
local FFlagMomentsNavigationEvent = require(Moments.Flags.FFlagMomentsNavigationEvent)
local FFlagMomentsEngagementToasts = require(Moments.Flags.FFlagMomentsEngagementToasts)

local useEngagementToastSurface =
	if FFlagMomentsEngagementToasts then require(Moments.Engagement.useEngagementToastSurface) else nil

local FFlagMomentsFixRecommendationImpressionLifecycle = require(Moments.Flags.FFlagMomentsFixRecommendationImpressionLifecycle)
local FFlagMomentsFlushDwellBeforeNavigation = require(Moments.Flags.FFlagMomentsFlushDwellBeforeNavigation)

local FFlagMomentsPersonalizedRecommendationsEntryPoint = require(Moments.Flags.FFlagMomentsPersonalizedRecommendationsEntryPoint)
local useCreationEntry = require(Moments.Hooks.useCreationEntry)
local useUploadHost = require(Moments.Hooks.useUploadHost)
local logCreateIntent = require(Moments.Analytics.logCreateIntent)
local GetUploadStore = require(Moments.Stores.GetUploadStore)
local SignalsReact = require(parent.SignalsReact)
local MomentOverlayInsetContext = require(Moments.Components.Feed.Items.Moment.MomentOverlayInsetContext)
local FFlagMomentsFeedAboveNavBar = require(Moments.Flags.FFlagMomentsFeedAboveNavBar)
local FFlagMomentsHideNavBarOnScroll = require(Moments.Flags.FFlagMomentsHideNavBarOnScroll)
local FIntMomentsNavBarHideAfterSwipes = require(Moments.Flags.FIntMomentsNavBarHideAfterSwipes)
local FFlagMomentsFixFeedForDeviceSafeInsets = require(Moments.Flags.FFlagMomentsFixFeedForDeviceSafeInsets)
local shouldUseDeviceSafeInsets = require(parent.Display).shouldUseDeviceSafeInsets
local v = FFlagMomentsFixFeedForDeviceSafeInsets and shouldUseDeviceSafeInsets
local GetImmersiveChromeStore = require(Moments.Stores.GetImmersiveChromeStore)
local MomentsLocalStorage = require(parent.MomentsCommon.MomentsLocalStorage)
local MomentsLocalStorageKeys = require(parent.MomentsCommon.MomentsLocalStorageKeys)
local useMomentsSession = require(Moments.Stores.GetMomentsStore.MomentsSessionContext).useMomentsSession
local createMomentsFeedSource = require(Moments.Stores.GetMomentsStore.createMomentsFeedSource)
local MomentsFeedType = require(Moments.Enums.MomentsFeedType)
local FFlagMomentsFollowingFeed = require(Moments.Flags.FFlagMomentsFollowingFeed)
local FFlagMomentsRecommendationFeedType = require(Moments.Flags.FFlagMomentsRecommendationFeedType)
local useFeedSelection = if FFlagMomentsFollowingFeed then require(Moments.Hooks.useFeedSelection) else nil
local FeedSwitchFade = if FFlagMomentsFollowingFeed then require(Moments.Components.FeedSwitchFade) else nil

local SignalTracker = require(Moments.SignalTracker)
local createSignalTracker = SignalTracker.createSignalTracker

local SharedFlags = require(parent.SharedFlags)
local FFlagMomentsCreateAvatarPosts = SharedFlags.FFlagMomentsCreateAvatarPosts
local FFlagEnableArgus = SharedFlags.FFlagEnableArgus
local FFlagMomentsRenderAvatarPostsInFeed = SharedFlags.FFlagMomentsRenderAvatarPostsInFeed
local FFlagMomentsPostFeedback = SharedFlags.FFlagMomentsPostFeedback
local FFlagMomentsPostFeedbackIxpEnabled = require(Moments.Flags.FFlagMomentsPostFeedbackIxpEnabled)
local isStudio = require(parent.MomentsCommon.isStudio)
local reportModalCovering = require(parent.MomentsCommon).Media.reportModalCovering
local accountSettingsCovering = require(Moments.Components.Feed.accountSettingsCovering)
local GetFFlagArgusStudioMockFeed = require(Moments.Flags.GetFFlagArgusStudioMockFeed)
local createMockFeedSource = Feed.createMockFeedSource

local signalTracker = if FFlagEnableArgus then createSignalTracker() else nil
local MomentUnavailableDialog = require(Moments.Components.MomentUnavailableDialog)

local createRecommendationTelemetry = Feed.createRecommendationTelemetry

local MomentsCommon = require(parent.MomentsCommon)
local Analytics = MomentsCommon.Analytics
local EventNames = Analytics.EventNames
local SessionManager = Analytics.SessionManager
local FunnelEventNames = Analytics.FunnelEventNames
local fireAnalyticsEvent = Analytics.fireAnalyticsEvent
local fireFunnelAnalyticsEvent = Analytics.fireFunnelAnalyticsEvent
local useMomentsGating = MomentsCommon.Hooks.useMomentsGating

local uploadLogger
local function getUploadLogger() -- 3 equivalent calls inferred from this helper
	if uploadLogger == nil then
		uploadLogger = require(parent.Loggers).Logger:new("Moments.Upload")
	end
	return uploadLogger
end

local function useTabFeedToastSurface(signalState: boolean, flag: boolean) -- 1 equivalent call inferred from this helper
	local navigationFocus = useNavigationFocus()
	local momentsTabIsVisible = useMomentsTabIsVisible()
	local v = navigationFocus and momentsTabIsVisible or signalState

	if useEngagementToastSurface ~= nil then
		useEngagementToastSurface(v, flag)
	end
end

local function TrendingScreen(props)
	local state, setState = React.useState(function()
		return not MomentsLocalStorage.getField(MomentsLocalStorageKeys.CreateTooltipSeen)
	end)
	local state2, setState2 = React.useState(false)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local bottomInset = useScreenBottomInset()

	local result = fn()

	local feedPlaybackActive = useFeedPlaybackActive()
	local momentsTabIsVisible = true
	local signalState = false
	if FFlagMomentsNavigationEvent then
		momentsTabIsVisible = useMomentsTabIsVisible()

		signalState = SignalsReact.useSignalState(GetMomentsPreferencesStore(false).getIsTeleporting)
	end

	local momentsSession = useMomentsSession()

	local momentsHost = useMomentsHost()
	local openOwnMoments = momentsHost.openOwnMoments

	local openAvatarMomentsCreation =
		if FFlagMomentsCreateAvatarPosts then momentsHost.openAvatarMomentsCreation else nil

	local momentsGating = useMomentsGating()
	local platformIntegrationEnabled = momentsGating.isFlyoutEntryEnabled and momentsGating.platformIntegrationEnabled
	local isCreationEnabled = momentsGating ~= nil and momentsGating.isCreationEnabled

	local creationEntry = useCreationEntry()

	local host = useUploadHost({
		onExit = creationEntry.onExitCreation,
		captureSource = creationEntry.captureSource,
		postFeedback = if FFlagMomentsPostFeedback then true else nil,
		logsPostFeedbackExposure = if FFlagMomentsPostFeedbackIxpEnabled then true else nil,
	})

	React.useEffect(function()
		local sessionId = SessionManager.getSessionId(FunnelEventNames.FunnelTypes.AppNavigation)
			or SessionManager.startSession(FunnelEventNames.FunnelTypes.AppNavigation)
		fireFunnelAnalyticsEvent(
			FunnelEventNames.FunnelTypes.AppNavigation,
			FunnelEventNames.AppNavigationSteps.TrendingScreenView,
			sessionId
		)
	end, {})

	local onDeepLinkedMomentUnavailable = React.useCallback(function()
		setState2(true)
	end, {})

	local trendingSource = React.useMemo(function()
		if isStudio() and GetFFlagArgusStudioMockFeed() then
			return createMockFeedSource()
		end
		return createMomentsFeedSource(momentsSession.getMomentsSessionId, {
			signalTracker = signalTracker,
			onDeepLinkedMomentUnavailable = onDeepLinkedMomentUnavailable,
		})
	end, { momentsSession, onDeepLinkedMomentUnavailable })

	local recommendationTelemetry = React.useMemo(function()
		if not FFlagEnableArgus then
			return nil
		end
		return createRecommendationTelemetry({
			getMomentsSessionId = momentsSession.getMomentsSessionId,
			signalTracker = signalTracker,
			feedType = if FFlagMomentsRecommendationFeedType then MomentsFeedType.Trending else nil,
		})
	end, { momentsSession })

	local recommendationTelemetry2
	if FFlagMomentsRecommendationFeedType and FFlagMomentsFollowingFeed then
		recommendationTelemetry2 = React.useMemo(function()
			if not FFlagEnableArgus then
				return nil
			end
			return createRecommendationTelemetry({
				getMomentsSessionId = momentsSession.getMomentsSessionId,
				signalTracker = signalTracker,
				feedType = MomentsFeedType.Following,
			})
		end, { momentsSession })
	end

	local isMobilePortrait = false
	if FFlagMomentsHideNavBarOnScroll then
		isMobilePortrait = MomentsCommon.Hooks.useFormFactor() == MomentsCommon.Enums.FormFactor.MobilePortrait
	end

	local appNavBarHideAfterSwipes
	if FFlagMomentsHideNavBarOnScroll and AppNavBar.getScrollAwayEnabled() and bottomInset > 0 and isMobilePortrait then
		appNavBarHideAfterSwipes = FIntMomentsNavBarHideAfterSwipes
	end

	local flag = appNavBarHideAfterSwipes ~= nil and appNavBarHideAfterSwipes > 0

	local signalState2 = SignalsReact.useSignalState(GetImmersiveChromeStore(false).getOverlayCovering)

	local signalState3 = SignalsReact.useSignalState(reportModalCovering.getCovering)
	local signalState4 = false
	if FFlagMomentsPersonalizedRecommendationsEntryPoint then
		signalState4 = SignalsReact.useSignalState(accountSettingsCovering.getCovering)
	end
	local active = not creationEntry.isCreating
		and not signalState2
		and not state2
		and not signalState3
		and not signalState4
	if FFlagMomentsFixRecommendationImpressionLifecycle then
		active = active and feedPlaybackActive
	end
	if FFlagMomentsEngagementToasts then
		useTabFeedToastSurface(signalState2, not (active and feedPlaybackActive) or creationEntry.showFtux) -- inferred equivalent call
	end

	local playbackActive = feedPlaybackActive
		and not creationEntry.isCreating
		and not state2
		and not signalState3
		and not signalState4
	if result.isOpen then
		active = false
		playbackActive = false
	end

	local inactiveDestination
	if FFlagMomentsNavigationEvent then
		if signalState then
			inactiveDestination = NavigationDestinationType.ExperienceJoin
		elseif creationEntry.isCreating then
			inactiveDestination = NavigationDestinationType.Create
		elseif signalState3 then
			inactiveDestination = NavigationDestinationType.Report
		elseif momentsTabIsVisible then
			inactiveDestination = nil
		else
			inactiveDestination = NavigationDestinationType.Exit
		end
	end

	local refreshFeed = React.useCallback(function(p)
		local current = ref.current
		if current ~= nil then
			current.refresh(p)
		end
	end, {})

	local flushView = React.useCallback(function(p)
		local current = ref.current
		if current ~= nil then
			current.flushView(p)
		end
	end, {})

	local v2 = if FFlagMomentsCreateAvatarPosts
		then React.useCallback(function()
			logCreateIntent(FunnelEventNames.CreationIntentSource.TopBar)
			if FFlagMomentsNavigationEvent then
				flushView(NavigationDestinationType.Create)
			end
			if openAvatarMomentsCreation ~= nil then
				openAvatarMomentsCreation()
			end
		end, { flushView, openAvatarMomentsCreation })
		else nil

	local v3 = if FFlagMomentsCreateAvatarPosts and openAvatarMomentsCreation ~= nil then v2 else nil

	local feedSelection = if useFeedSelection ~= nil
		then useFeedSelection({
			trendingSource = trendingSource,
			trendingTelemetry = recommendationTelemetry,
			followingTelemetry = if FFlagMomentsRecommendationFeedType then recommendationTelemetry2 else nil,
			refreshFeed = refreshFeed,
			flushView = flushView,
		})
		else nil

	local source = if feedSelection ~= nil then feedSelection.source else trendingSource
	local telemetry = if feedSelection ~= nil then feedSelection.telemetry else recommendationTelemetry

	React.useEffect(function()
		if not FFlagMomentsFlushDwellBeforeNavigation or props.navigation.addListener == nil then
			return nil
		end

		local listener = props.navigation.addListener(RoactNavigation.Events.WillBlur, function()
			flushView()
		end)
		return function()
			listener.remove()
		end
	end, { props.navigation, flushView })

	React.useEffect(function()
		local reloadPageConnection = RobloxAppEvents.ReloadPage:connect(function(p)
			if p == AppPage.Moments then
				result.onClose()

				if feedSelection ~= nil and feedSelection.getSelected() == MomentsFeedType.Following then
					feedSelection.select(MomentsFeedType.Trending)
					return
				end
				refreshFeed()
			end
		end)

		return function()
			reloadPageConnection:disconnect()
		end
	end, { refreshFeed, feedSelection, result.onClose })

	local uploadStore = GetUploadStore(false)
	local current = SignalsReact.useSignalState(uploadStore.getState)
	local signalState5 = SignalsReact.useSignalState(uploadStore.getUploadedMoment)
	React.useEffect(function()
		if current ~= "Success" then
			ref2.current = current
			return
		end
		if ref2.current ~= "Success" then
			ref2.current = current

			if feedSelection ~= nil and feedSelection.getSelected() == MomentsFeedType.Following then
				getUploadLogger():debug("event=feed_upload_skipped_on_following") -- inferred equivalent call
				return
			end
			result.onClose()
			local refCurrent = ref.current
			if type(signalState5) == "table" and signalState5.momentId ~= nil and refCurrent ~= nil then
				getUploadLogger():debug( -- inferred equivalent call
					"event=feed_prepend_uploaded momentId={} assetId={}",
					signalState5.momentId,
					tostring(signalState5.assetId)
				)
				refCurrent.prependMoment(signalState5)
			else
				getUploadLogger():debug( -- inferred equivalent call
					"event=feed_refresh_after_upload uploadedMoment={} hasController={}",
					tostring(signalState5),
					tostring(refCurrent ~= nil)
				)
				refreshFeed()
			end
		end
	end, { current, signalState5, refreshFeed, feedSelection, result.onClose })

	local onFtuxTooltipDismissed = React.useCallback(function()
		setState(false)
		MomentsLocalStorage.setField(MomentsLocalStorageKeys.CreateTooltipSeen, true)
	end, {})

	local callback = React.useCallback(function()
		logCreateIntent(FunnelEventNames.CreationIntentSource.TopBar)
		creationEntry.onCreatePressed()
	end, { creationEntry.onCreatePressed })

	local onNavigateToTrending = React.useCallback(function()
		fireAnalyticsEvent(EventNames.FeedHomeButtonPressed)
		if feedSelection ~= nil then
			feedSelection.select(MomentsFeedType.Trending)
			return
		end
		refreshFeed(if FFlagMomentsNavigationEvent then NavigationDestinationType.Trending else nil)
	end, { refreshFeed, feedSelection })

	local onNavigateToMyMoments = React.useCallback(function()
		fireAnalyticsEvent(EventNames.MyCreationButtonPressed)
		if openOwnMoments ~= nil then
			if FFlagMomentsFlushDwellBeforeNavigation then
				flushView(if FFlagMomentsNavigationEvent then NavigationDestinationType.MyMoments else nil)
			end
			openOwnMoments()
		end
	end, { openOwnMoments, flushView })

	local callback2 = React.useCallback(function(p)
		if p == MomentsFeedType.Trending then
			onNavigateToTrending()
		elseif feedSelection ~= nil then
			feedSelection.select(p)
		end
	end, { onNavigateToTrending, feedSelection })

	local header = React.useMemo(
		function()
			return React.createElement(TopBar, {
				isBaseScreen = true,
				onSearch = result.onSearch,
				showTopScrim = true,

				showFtuxTooltip = state and feedPlaybackActive and isCreationEnabled and not result.isOpen,
				showHamburger = platformIntegrationEnabled,
				onFtuxTooltipDismissed = onFtuxTooltipDismissed,
				onCreatePressed = if isCreationEnabled then callback else nil,
				onCreateAvatarMomentPressed = if FFlagMomentsCreateAvatarPosts then v3 else nil,

				onNavigateToTrending = onNavigateToTrending,
				onNavigateToMyMoments = onNavigateToMyMoments,
				selectedFeedType = if feedSelection ~= nil then feedSelection.selected else nil,
				onFeedTypeSelected = if feedSelection ~= nil then callback2 else nil,
			})
		end,
		{
			state,
			feedPlaybackActive,
			isCreationEnabled,
			platformIntegrationEnabled,
			onFtuxTooltipDismissed,
			callback,
			if FFlagMomentsCreateAvatarPosts then v3 else nil,
			onNavigateToTrending,
			onNavigateToMyMoments,
			callback2,
			feedSelection,
			result.onSearch,
			result.isOpen,
		}
	)

	local top = 0
	if FFlagMomentsFixFeedForDeviceSafeInsets then
		local deviceInsets = MomentsCommon.Hooks.useDeviceInsets()
		top = if shouldUseDeviceSafeInsets then deviceInsets.top else 0
	end

	local renderFeedContainer = React.useCallback(function(feed)
		local feed2 = React.createElement(MomentOverlayInsetContext.Context.Provider, {
			value = bottomInset,
		}, {
			Feed = feed,
		})

		local ratioContext = MomentOverlayInsetContext.RatioContext
		if flag and ratioContext ~= nil then
			feed2 = React.createElement(
				ratioContext.Provider,
				{
					value = AppNavBar.VisibilityControl.getFooterBinding(),
				},
				{ Feed = feed2 }
			)
		end

		local padding
		if FFlagMomentsFeedAboveNavBar and not flag then
			padding = { bottom = UDim.new(0, bottomInset) }
		end

		return React.createElement(View, {
			backgroundStyle = if FFlagMomentsRenderAvatarPostsInFeed then { Transparency = 1 } else nil,

			tag = { ["size-full"] = not v },
			Position = if v then UDim2.fromOffset(0, -top) else nil,
			Size = if v then UDim2.new(1, 0, 1, top) else nil,
			testId = "--moments-feed-container-full-bleed",
			padding = padding,
			ZIndex = Constants.DisplayOrder.Feed,
		}, {
			Feed = feed2,
			SwitchFade = if FeedSwitchFade ~= nil and feedSelection ~= nil
				then React.createElement(FeedSwitchFade, {
					feedKey = feedSelection.selected,
					ZIndex = 2,
				})
				else nil,
		})
	end, { bottomInset, top, feedSelection, flag })

	return React.createElement(View, {
		backgroundStyle = if FFlagMomentsRenderAvatarPostsInFeed then { Transparency = 1 } else nil,

		tag = {
			["size-full"] = FFlagMomentsRenderAvatarPostsInFeed,
			["size-full bg-surface-0"] = not FFlagMomentsRenderAvatarPostsInFeed,
		},
	}, {
		Surface = React.createElement(MomentsFeedSurface, {
			source = source,
			active = active,
			playbackActive = playbackActive,
			telemetry = telemetry,
			inactiveDestination = inactiveDestination,
			controllerRef = ref,
			trackSurfaceLoad = true,
			header = header,
			renderFeedContainer = renderFeedContainer,
			emptyState = if feedSelection ~= nil then feedSelection.emptyState else nil,
			caughtUpState = if feedSelection ~= nil then feedSelection.caughtUpState else nil,
			appNavBarHideAfterSwipes = appNavBarHideAfterSwipes,
		}),

		Search = if result.isOpen and result.provider ~= nil
			then React.createElement(View, {
				tag = "size-full",
				ZIndex = Constants.DisplayOrder.Modals,
				padding = { bottom = UDim.new(0, bottomInset) },
			}, {
				Screen = React.createElement(require(Moments.Components.MomentSearch.MomentSearchContainer), {
					provider = result.provider,
					onBack = result.onClose,

					playbackActive = feedPlaybackActive
						and not signalState3
						and not creationEntry.isCreating
						and not signalState2
						and not state2
						and not signalState4,

					bottomInset = bottomInset,
				}),
			})
			else nil,

		MomentUnavailableDialog = if feedPlaybackActive and state2
			then React.createElement(MomentUnavailableDialog, {
				onDismiss = function()
					setState2(false)
				end,
			})
			else nil,

		CreationFlowOverlay = if creationEntry.isCreating
			then React.createElement(View, {
				tag = "size-full",
				ZIndex = Constants.DisplayOrder.Modals,
			}, {
				Screen = React.createElement(CreationFlowScreen, { host = host }),
			})
			else nil,

		FtuxOverlay = if creationEntry.showFtux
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

return TrendingScreen