local GameDetail = script:FindFirstAncestor("GameDetail")
local parent = GameDetail.Parent

local FFlagSduiEdpRenderStarted = require(GameDetail.Flags.FFlagSduiEdpRenderStarted)
local ExperienceDetailsPageUtils = require(script.Parent.ExperienceDetailsPageUtils)
local ExperienceDetailsPageConstants = require(script.Parent.ExperienceDetailsPageConstants)
local ExperienceDetailsPageScopeFields = require(script.Parent.ExperienceDetailsPageScopeFields)
local fetchExperienceDetailsPage = require(script.Parent.fetchExperienceDetailsPage)
local getExperienceDetailsPageKey = require(script.Parent.getExperienceDetailsPageKey)
local PeekViewTopBar = require(script.Parent.PeekViewTopBar)
local useEdpFunctionallyReadyLogger = require(script.Parent.useEdpFunctionallyReadyLogger)
local createExperienceDetailsPageTimer = require(script.Parent.createExperienceDetailsPageTimer)
local useMotionJitterMetric = require(script.Parent.useMotionJitterMetric)
local ExperienceDetailsFallbackActionBar = require(script.Parent.Fallback.ExperienceDetailsFallbackActionBar)
local ExperienceDetailsFallbackFeed = require(script.Parent.Fallback.ExperienceDetailsFallbackFeed)

local setTabBarVisible = require(parent.AppTabBarRodux).Actions.SetTabBarVisible
local gameDetailsPeekViewEvents = require(parent.DiscoveryAnalytics).Events.gameDetailsPeekViewEvents

local Navigation = require(parent.Navigation)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local PeekView = require(parent.PeekView)
local useTokens = Foundation.Hooks.useTokens
local useNavigation = require(parent.Navigation).useNavigation
local PeekViewWithTopBar = PeekView.PeekViewWithTopBar
local PeekViewState = PeekView.PeekViewState
local getSafeAreaSize = require(parent.InputUi).getSafeAreaSize
local useDeviceInsets = require(parent.Responsive).useDeviceInsets
local DataHydration = require(parent.DataHydration)

local useTopBarHeight = require(parent.RobloxAppHooks).useTopBarHeight
local useScreenSize = require(parent.RobloxAppHooks).useScreenSize
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local RoactServiceTags = require(parent.RoactServiceTags)
local AppEventIngestService = RoactServiceTags.AppEventIngestService
local AppSessionService = RoactServiceTags.AppSessionService
local SessionType = require(parent.RobloxAppSessionization).SessionType
local AppPage = require(parent.RobloxAppEnums).AppPage

local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local GameDetailTelemetry = require(parent.GameDetailTelemetry)
local EDPTTIConstants = GameDetailTelemetry.EDPTTIConstants

local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local getSduiClientPageScope = SduiSharedUtilities.getSduiClientPageScope
local SduiSurfaceLoadTimeTracker = SduiSharedUtilities.SduiSurfaceLoadTimeTracker
local usePageScopeRef = SduiSharedUtilities.usePageScopeRef
local SduiFeatureEntryPoint = SduiSharedUtilities.SduiFeatureEntryPoint
local SduiPageEntryPoint = SduiSharedUtilities.SduiPageEntryPoint
local UiStatus = SduiSharedUtilities.UiStatus
local usePublishContainerWidth = SduiSharedUtilities.usePublishContainerWidth
local useUiStatus = SduiSharedUtilities.useUiStatus
local useEntrySurfacing = SduiSharedUtilities.useEntrySurfacing
local FilterPlayWithReward = ExperienceDetailsPageScopeFields.FilterPlayWithReward

local CompositionTags = require(parent.AppComposition).CompositionTags

local ExperienceDetailsPersistentActionBar = require(script.Parent.ExperienceDetailsPersistentActionBar)

local SharedFlags = require(parent.SharedFlags)
local FFlagSduiContainerQueries = SharedFlags.FFlagSduiContainerQueries
local FFlagEDPTTIParityDefinitions = SharedFlags.FFlagEDPTTIParityDefinitions
local FFlagSduiPageEntryUseSharedHooks = SharedFlags.FFlagSduiPageEntryUseSharedHooks
local FFlagEnableMotionJitterMetric = SharedFlags.FFlagEnableMotionJitterMetric
local FFlagSduiEdpPersistentActionBarPlayButton = SharedFlags.FFlagSduiEdpPersistentActionBarPlayButton
local FFlagLuaAppEdpBottomSheetPeekViewEvents = SharedFlags.FFlagLuaAppEdpBottomSheetPeekViewEvents

local function ExperienceDetailsPeekView(pageProps)
	local universeId = ExperienceDetailsPageUtils.getUniverseId(pageProps)
	local analyticsSource = ExperienceDetailsPageUtils.getAnalyticsSource(pageProps)
	local tilePositionIndex = ExperienceDetailsPageUtils.getTilePositionIndex(pageProps)
	local fn = ExperienceDetailsPageUtils.getFromPropsOrNavigationParams(pageProps, "onPeekViewClosed")
	local experienceDetailsPageKey = getExperienceDetailsPageKey(universeId)
	usePageScopeRef(experienceDetailsPageKey)
	local result = React.useMemo(function()
		local result = ExperienceDetailsPageUtils.getFromPropsOrNavigationParams(pageProps, "pageTimer")

		local v
		if FFlagEDPTTIParityDefinitions then
			v = result or createExperienceDetailsPageTimer(experienceDetailsPageKey, {
				page = "Untracked",
				category = EDPTTIConstants.EDP_IMPLEMENTATION.SDUI_PEEK_VIEW,
			})
		else
			v = result or SduiSurfaceLoadTimeTracker.createLoadTimerWithSurfaceLoadTime(experienceDetailsPageKey, {
				eventName = EDPTTIConstants.EDP_TTI_EVENT_NAME,
				metadata = {
					page = "Untracked",
					category = EDPTTIConstants.EDP_IMPLEMENTATION.SDUI_PEEK_VIEW,
				},
				manualSurfaceReady = true,
			})
		end

		getSduiClientPageScope(experienceDetailsPageKey).set(
			SduiSurfaceLoadTimeTracker.SURFACE_LOAD_TIME_PAGE_SCOPE_KEY,
			v
		)
		return v
	end, {})

	if FFlagSduiEdpRenderStarted then
		result.logRenderStarted()
	end
	useEdpFunctionallyReadyLogger(result, universeId)

	local tokens = useTokens()
	local navigation = useNavigation()
	local roactService = useRoactService(AppEventIngestService)
	local roactService2 = useRoactService(AppSessionService)
	local dispatch = useDispatch()
	React.useEffect(function()
		dispatch(setTabBarVisible(false))
	end, { dispatch })

	local referralSource = ExperienceDetailsPageUtils.getFromPropsOrNavigationParams(pageProps, "referralSource")
	local experienceJoinData = ExperienceDetailsPageUtils.getFromPropsOrNavigationParams(
		pageProps,
		"experienceJoinData"
	)
	local placeIdOverride = ExperienceDetailsPageUtils.getFromPropsOrNavigationParams(pageProps, "placeIdOverride")
	React.useEffect(function()
		local sduiClientPageScope = getSduiClientPageScope(experienceDetailsPageKey)
		sduiClientPageScope.set("referralSource", referralSource)
		sduiClientPageScope.set("experienceJoinData", experienceJoinData)
		sduiClientPageScope.set("placeId", placeIdOverride)
		sduiClientPageScope.set("launchSource", "LuaGameCard")
		sduiClientPageScope.set(FilterPlayWithReward, nil)
	end, { experienceDetailsPageKey, referralSource, experienceJoinData, placeIdOverride })

	local topBarHeight = useTopBarHeight()
	local screenSize = useScreenSize()
	local deviceInsets = useDeviceInsets()
	local safeAreaSize = getSafeAreaSize(screenSize, deviceInsets)
	local offset = math.min(safeAreaSize.X.Offset, 640)
	local publishContainerWidth
	if FFlagSduiContainerQueries then
		publishContainerWidth = usePublishContainerWidth(experienceDetailsPageKey)
	end
	local ref = React.useRef(nil)
	local bottomDockedContainerHeight, setBottomDockedContainerHeight = React.useState(function()
		return tokens.Padding.Medium + tokens.Size.Size_1200
	end)

	local onAbsoluteSizeChange = React.useCallback(function(guiObject)
		local v = guiObject.AbsoluteSize.Y
		if v > 0 then
			local sum = tokens.Padding.Medium + tokens.Size.Size_1200
			local medium = tokens.Padding.Medium
			if v <= sum + medium then v = sum end
			setBottomDockedContainerHeight(v)
		end
	end, { tokens })

	local entrySurfacing = useEntrySurfacing(
		experienceDetailsPageKey,
		ExperienceDetailsPageConstants.EDP_FEED_IDENTIFIER,
		"peekView"
	)
	local heightOffset = entrySurfacing and entrySurfacing.heightOffset or 0
	local udim = UDim.new(0, offset + bottomDockedContainerHeight + heightOffset)

	local result2 = useSelector(function(p)
		return p.GameDetailsPeekView.viewState
	end)
	local result3 = ExperienceDetailsPageUtils.getFromPropsOrNavigationParams(pageProps, "mountAsFullView")
	local mountAsFullView
	if result3 ~= nil then
		mountAsFullView = result3
	else
		mountAsFullView = result2 == PeekViewState.Full or result2 == PeekViewState.Extended
	end
	local isClosed = result2 == PeekViewState.Closed

	if FFlagEnableMotionJitterMetric then
		useMotionJitterMetric(
			ref,
			ExperienceDetailsPageConstants.EDP_PEEK_VIEW_SURFACE,
			true,
			"CanvasPosition"
		)
	end

	local onClose = React.useCallback(function()
		if fn and typeof(fn) == "function" then
			fn()
		end
		navigation.clearAppScreens({ AppPage.GameDetail })
		if roactService2 then
			roactService2:RemoveSession(SessionType.StructuralIdentifier.GameDetailSource)
		end
	end, { navigation, roactService2, fn, universeId, analyticsSource, tilePositionIndex })

	React.useEffect(function()
		if universeId and result then
			fetchExperienceDetailsPage(universeId, result)
		end
	end, { universeId, result })

	local uiStatus = useUiStatus(experienceDetailsPageKey)
	React.useEffect(function()
		if uiStatus == UiStatus.Error and universeId then
			DataHydration.Game.getGameInfoStore(false).getAndFetchGameInfo(universeId, function(p)
				return p == nil or p.creator == nil
			end)
			DataHydration.Game.getAgeRecommendationStore(false).getAndFetchAgeRecommendation(universeId)
		end
	end, { uiStatus, universeId })

	local refresh = React.useCallback(function()
		if universeId and result then
			fetchExperienceDetailsPage(universeId, result, true)
		end
	end, { universeId, result })

	local onViewStateChanged = React.useCallback(
		function(viewState, p)
			local universeId2 = universeId or ""
			if universeId and viewState == PeekViewState.Brief then
				if result2 == PeekViewState.Brief then
					gameDetailsPeekViewEvents(
						roactService,
						"SwitchGame",
						universeId2,
						analyticsSource,
						tilePositionIndex,
						if FFlagLuaAppEdpBottomSheetPeekViewEvents then ExperienceDetailsPageConstants.EDP_PEEK_VIEW_SURFACE else nil
					)
				elseif p == PeekViewState.Closed then
					gameDetailsPeekViewEvents(
						roactService,
						"OpenPeekView",
						universeId2,
						analyticsSource,
						tilePositionIndex,
						if FFlagLuaAppEdpBottomSheetPeekViewEvents then ExperienceDetailsPageConstants.EDP_PEEK_VIEW_SURFACE else nil
					)
				end
			end

			dispatch({ type = "SetGameDetailsPeekViewState", viewState = viewState })
			if universeId and viewState == PeekViewState.Full and p == PeekViewState.Brief then
				gameDetailsPeekViewEvents(
					roactService,
					"GoToFullView",
					universeId2,
					analyticsSource,
					tilePositionIndex,
					if FFlagLuaAppEdpBottomSheetPeekViewEvents then ExperienceDetailsPageConstants.EDP_PEEK_VIEW_SURFACE else nil
				)
			end

			if viewState == PeekViewState.Closed then
				onClose()
			end
		end,
		{ dispatch, roactService, universeId, analyticsSource, tilePositionIndex, result2, onClose }
	)

	if universeId == nil then
		return nil
	end

	return React.createElement(PeekViewWithTopBar, {
		topBarHeight = topBarHeight,
		bottomDockedContainerHeight = bottomDockedContainerHeight,
		fullViewContentHeight = UDim.new(1, -topBarHeight),
		briefViewContentHeight = udim,
		onViewStateChanged = onViewStateChanged,
		viewChangedEventMeta = {
			universeId = universeId,
			source = analyticsSource,
			index = tilePositionIndex,
		},
		mountAsFullView = mountAsFullView,
		mountAnimation = isClosed,
		scrollingFrameRef = ref,
		topBarSlot = React.createElement(PeekViewTopBar, {
			pageProps = pageProps,
			onClose = onClose,
		}),

		contentSlot = React.createElement("Frame", {
			ref = if FFlagSduiContainerQueries then publishContainerWidth else nil,
			Size = UDim2.new(1, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
		}, {
			Content = React.createElement(SduiPageEntryPoint, {
				appPage = AppPage.GameDetail,
				configKey = experienceDetailsPageKey,
				identifier = if FFlagSduiPageEntryUseSharedHooks
					then ExperienceDetailsPageConstants.EDP_FEED_IDENTIFIER
					else ExperienceDetailsPageUtils.getResolvedIdentifier(
						experienceDetailsPageKey,
						ExperienceDetailsPageConstants.EDP_FEED_IDENTIFIER_SUFFIX
					),
				pageTimer = result,
				backgroundStyle = tokens.Color.Surface.Surface_100,
				includeNavigationHeaderBar = false,
				scrollingFrameRef = ref,
				contentTag = CompositionTags.ContentRegion.Body,
				loadingSlot = React.createElement(ExperienceDetailsFallbackFeed.Skeleton, {
					universeId = universeId,
					isSmallScreen = true,
					launchSource = "LuaGameCard",
				}),
				errorSlot = React.createElement(ExperienceDetailsFallbackFeed.Error, {
					universeId = universeId,
					refresh = refresh,
					isSmallScreen = true,
					launchSource = "LuaGameCard",
					referralSource = referralSource,
					experienceJoinData = experienceJoinData,
					placeIdOverride = placeIdOverride,
				}),
				snackbarPortalLayoutOrder = 2147483647,
			}),
		}),
		bottomBarSlot = if FFlagSduiEdpPersistentActionBarPlayButton
			then React.createElement(ExperienceDetailsPersistentActionBar, {
				universeId = universeId,
				configKey = experienceDetailsPageKey,
				loadTimer = result,
				launchSource = "LuaGameCard",
				referralSource = referralSource,
				experienceJoinData = experienceJoinData,
				placeIdOverride = placeIdOverride,
				onAbsoluteSizeChange = onAbsoluteSizeChange,
			})
			else React.createElement(SduiFeatureEntryPoint, {
				appPage = AppPage.GameDetail,
				configKey = experienceDetailsPageKey,
				identifier = ExperienceDetailsPageConstants.EDP_ACTION_BAR_IDENTIFIER,
				loadTimer = result,
				AutomaticSize = Enum.AutomaticSize.XY,
				onAbsoluteSizeChange = onAbsoluteSizeChange,
				loadingSlot = React.createElement(ExperienceDetailsFallbackActionBar.Skeleton, {
					universeId = universeId,
					launchSource = "LuaGameCard",
					referralSource = referralSource,
					experienceJoinData = experienceJoinData,
					placeIdOverride = placeIdOverride,
				}),
				errorSlot = React.createElement(ExperienceDetailsFallbackActionBar.Error, {
					universeId = universeId,
					launchSource = "LuaGameCard",
					referralSource = referralSource,
					experienceJoinData = experienceJoinData,
					placeIdOverride = placeIdOverride,
				}),
			}),
	})
end

return React.memo(ExperienceDetailsPeekView)