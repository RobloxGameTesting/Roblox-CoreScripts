local GameDetail = script:FindFirstAncestor("GameDetail")
local parent = GameDetail.Parent

local FFlagSduiEdpRenderStarted = require(GameDetail.Flags.FFlagSduiEdpRenderStarted)
local ExperienceDetailsPageUtils = require(script.Parent.ExperienceDetailsPageUtils)
local ExperienceDetailsPageConstants = require(script.Parent.ExperienceDetailsPageConstants)
local ExperienceDetailsPageScopeFields = require(script.Parent.ExperienceDetailsPageScopeFields)
local ExperienceDetailsBottomSheetTopBar = require(script.Parent.ExperienceDetailsBottomSheetTopBar)
local fetchExperienceDetailsPage = require(script.Parent.fetchExperienceDetailsPage)
local getExperienceDetailsPageKey = require(script.Parent.getExperienceDetailsPageKey)
local removeGameDetailSessionIfDeparted = require(script.Parent.removeGameDetailSessionIfDeparted)
local useEdpFunctionallyReadyLogger = require(script.Parent.useEdpFunctionallyReadyLogger)
local createExperienceDetailsPageTimer = require(script.Parent.createExperienceDetailsPageTimer)
local useMotionJitterMetric = require(script.Parent.useMotionJitterMetric)
local ExperienceDetailsFallbackActionBar = require(script.Parent.Fallback.ExperienceDetailsFallbackActionBar)
local ExperienceDetailsFallbackFeed = require(script.Parent.Fallback.ExperienceDetailsFallbackFeed)

local setTabBarVisible = require(parent.AppTabBarRodux).Actions.SetTabBarVisible
local DiscoveryTypes = require(parent.DiscoveryTypes)
local gameDetailsPeekViewEvents = require(parent.DiscoveryAnalytics).Events.gameDetailsPeekViewEvents

local Navigation = require(parent.Navigation)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Sheet = Foundation.Sheet
local OverlayProvider = Foundation.OverlayProvider
local useTokens = Foundation.Hooks.useTokens
local useNavigation = Navigation.useNavigation
local getSafeAreaSize = require(parent.InputUi).getSafeAreaSize
local useDeviceInsets = require(parent.Responsive).useDeviceInsets
local DataHydration = require(parent.DataHydration)

local useTopBarHeight = require(parent.RobloxAppHooks).useTopBarHeight
local shouldUseDeviceSafeInsets = require(parent.Display).shouldUseDeviceSafeInsets
local useScreenSize = require(parent.RobloxAppHooks).useScreenSize
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local RoactServiceTags = require(parent.RoactServiceTags)
local AppEventIngestService = RoactServiceTags.AppEventIngestService
local AppSessionService = RoactServiceTags.AppSessionService
local SessionType = require(parent.RobloxAppSessionization).SessionType
local AppPage = require(parent.RobloxAppEnums).AppPage

local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useStore = RoactUtils.Hooks.RoactRodux.useStore
local useGetCurrentLegacyRoute = require(parent.DiscoveryRouting).useGetCurrentLegacyRoute
local hasPageInCurrentRoute = require(parent.DiscoveryRouting).hasPageInCurrentRoute
local PeekViewState = require(parent.PeekView).PeekViewState
local SetGameDetailsPeekViewState = require(GameDetail.PeekView.SetGameDetailsPeekViewState)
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
local FFlagEnableExperienceDetailsBottomSheetTopBar = SharedFlags.FFlagEnableExperienceDetailsBottomSheetTopBar
local FFlagEnableMotionJitterMetric = SharedFlags.FFlagEnableMotionJitterMetric
local FFlagSduiEdpPersistentActionBarPlayButton = SharedFlags.FFlagSduiEdpPersistentActionBarPlayButton
local FFlagLuaAppEdpBottomSheetPeekViewEvents = SharedFlags.FFlagLuaAppEdpBottomSheetPeekViewEvents
local FFlagSduiPlayWithRewardRefactor = SharedFlags.FFlagSduiPlayWithRewardRefactor
local FFlagFixOverlayTopInsetForDeviceSafeInsets = SharedFlags.FFlagFixOverlayTopInsetForDeviceSafeInsets

local function snapPointIndexFor(shouldMountAsFullView: boolean): number -- 2 equivalent calls inferred from this helper
	return if shouldMountAsFullView then 2 else 1
end

local function ExperienceDetailsBottomSheet(p)
	local universeId = ExperienceDetailsPageUtils.getUniverseId(p)
	local fn = ExperienceDetailsPageUtils.getFromPropsOrNavigationParams(p, "onPeekViewClosed")
	local experienceDetailsPageKey = getExperienceDetailsPageKey(universeId)

	usePageScopeRef(experienceDetailsPageKey)
	local result = React.useMemo(function()
		local result = ExperienceDetailsPageUtils.getFromPropsOrNavigationParams(p, "pageTimer")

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
	local roactService = useRoactService(AppSessionService)
	local dispatch = useDispatch()
	local roactService2
	if FFlagLuaAppEdpBottomSheetPeekViewEvents then
		roactService2 = useRoactService(AppEventIngestService)
	end

	local getCurrentLegacyRoute = useGetCurrentLegacyRoute()

	React.useEffect(function()
		dispatch(setTabBarVisible(false))
	end, { dispatch })

	local referralSource = ExperienceDetailsPageUtils.getFromPropsOrNavigationParams(p, "referralSource")
	local experienceJoinData = ExperienceDetailsPageUtils.getFromPropsOrNavigationParams(p, "experienceJoinData")
	local placeIdOverride = ExperienceDetailsPageUtils.getFromPropsOrNavigationParams(p, "placeIdOverride")

	React.useEffect(function()
		local sduiClientPageScope = getSduiClientPageScope(experienceDetailsPageKey)
		sduiClientPageScope.set("referralSource", referralSource)
		sduiClientPageScope.set("experienceJoinData", experienceJoinData)
		sduiClientPageScope.set("placeId", placeIdOverride)
		sduiClientPageScope.set("launchSource", "LuaGameCard")
		if FFlagSduiPlayWithRewardRefactor then
			sduiClientPageScope.set(FilterPlayWithReward, nil)
		end
	end, { experienceDetailsPageKey, referralSource, experienceJoinData, placeIdOverride })

	local topBarHeight
	if FFlagEnableExperienceDetailsBottomSheetTopBar then
		topBarHeight = useTopBarHeight()
	end
	local screenSize = useScreenSize()
	local deviceInsets = useDeviceInsets()

	if
		FFlagEnableExperienceDetailsBottomSheetTopBar
		and FFlagFixOverlayTopInsetForDeviceSafeInsets
		and shouldUseDeviceSafeInsets
	then
		topBarHeight += deviceInsets.top
	end

	local safeAreaSize = getSafeAreaSize(screenSize, deviceInsets)
	local offset = math.min(safeAreaSize.X.Offset, 640)
	local publishContainerWidth
	if FFlagSduiContainerQueries then
		publishContainerWidth = usePublishContainerWidth(experienceDetailsPageKey)
	end
	local ref
	if FFlagEnableExperienceDetailsBottomSheetTopBar then
		ref = React.useRef(nil)
	end
	local ref2 = React.useRef(nil)
	local state, ref3 = React.useState(nil)
	local state2, setState = React.useState(DiscoveryTypes.Constants.GAME_DETAILS_ACTION_BAR_HEIGHT)

	local onAbsoluteSizeChange = React.useCallback(function(guiObject)
		local y = guiObject.AbsoluteSize.Y
		if y > 0 then
			setState(y)
		end
	end, {})

	local entrySurfacing = useEntrySurfacing(
		experienceDetailsPageKey,
		ExperienceDetailsPageConstants.EDP_FEED_IDENTIFIER,
		"peekView"
	)
	local heightOffset = entrySurfacing and entrySurfacing.heightOffset or 0

	local snapPoints = React.useMemo(
		function()
			local v = offset + state2 + heightOffset + 25

			local v2
			if FFlagEnableExperienceDetailsBottomSheetTopBar then
				v2 = math.ceil(screenSize.Y) - deviceInsets.bottom - topBarHeight
			else
				v2 = safeAreaSize.Y.Offset
			end
			return { v, v2 }
		end,
		if FFlagEnableExperienceDetailsBottomSheetTopBar then {
			offset,
			state2,
			heightOffset,
			screenSize.Y,
			deviceInsets.bottom,
			topBarHeight,
		} else {
			offset,
			state2,
			heightOffset,
			safeAreaSize.Y.Offset,
		}
	)

	local result2 = ExperienceDetailsPageUtils.getFromPropsOrNavigationParams(p, "mountAsFullView")
	local shouldMountAsFullView = result2 == true
	local callback
	if FFlagLuaAppEdpBottomSheetPeekViewEvents then
		local store = useStore()
		local analyticsSource = ExperienceDetailsPageUtils.getAnalyticsSource(p)
		local tilePositionIndex = ExperienceDetailsPageUtils.getTilePositionIndex(p)

		local viewState = React.useMemo(function()
			return store:getState().GameDetailsPeekView.viewState
		end, {})
		if result2 ~= nil then
			shouldMountAsFullView = result2 == true
		else
			shouldMountAsFullView = viewState == PeekViewState.Full or viewState == PeekViewState.Extended
		end

		React.useEffect(function()
			if universeId and not shouldMountAsFullView then
				local text = viewState == PeekViewState.Brief and "SwitchGame"
					or viewState == PeekViewState.Closed and "OpenPeekView"
					or nil

				if text then
					gameDetailsPeekViewEvents(
						roactService2,
						text,
						universeId,
						analyticsSource,
						tilePositionIndex,
						ExperienceDetailsPageConstants.EDP_BOTTOM_SHEET_SURFACE
					)
				end
			end

			dispatch(
				SetGameDetailsPeekViewState(if shouldMountAsFullView then PeekViewState.Full else PeekViewState.Brief)
			)
			return function()
				if not hasPageInCurrentRoute(getCurrentLegacyRoute(), AppPage.GameDetail) then
					dispatch(SetGameDetailsPeekViewState(PeekViewState.Closed))
				end
			end
		end, {})

		local ref4 = React.useRef(snapPointIndexFor(shouldMountAsFullView)) -- inferred equivalent call
		callback = React.useCallback(function(_: number, current: number)
			local refCurrent = ref4.current
			ref4.current = current

			if navigation.isFocused() then
				dispatch(
					SetGameDetailsPeekViewState(
						if current == 2 then PeekViewState.Full else PeekViewState.Brief
					)
				)
			end
			if universeId and refCurrent == 1 and current == 2 then
				gameDetailsPeekViewEvents(
					roactService2,
					"GoToFullView",
					universeId,
					analyticsSource,
					tilePositionIndex,
					ExperienceDetailsPageConstants.EDP_BOTTOM_SHEET_SURFACE
				)
			end
		end, { roactService2, universeId, analyticsSource, tilePositionIndex, dispatch, navigation })
	end
	local defaultSnapPointIndex = snapPointIndexFor(shouldMountAsFullView) -- inferred equivalent call

	if FFlagEnableMotionJitterMetric then
		useMotionJitterMetric(
			ref2,
			ExperienceDetailsPageConstants.EDP_BOTTOM_SHEET_SURFACE,
			false,
			"AbsolutePosition"
		)
	end

	local onBack = React.useCallback(
		function()
			if navigation.isFocused() then
				local currentLegacyRoute = getCurrentLegacyRoute()
				if fn and typeof(fn) == "function" then
					fn()
				end
				navigation.goBack()
				removeGameDetailSessionIfDeparted(roactService, currentLegacyRoute)
			end
		end,
		{
			navigation,
			roactService,
			fn,
			getCurrentLegacyRoute,
		}
	)

	local onClose = React.useCallback(function()
		if navigation.isFocused() then
			if fn and typeof(fn) == "function" then
				fn()
			end
			navigation.clearAppScreens({ AppPage.GameDetail })
			if roactService then
				roactService:RemoveSession(SessionType.StructuralIdentifier.GameDetailSource)
			end
		end
	end, { navigation, roactService, fn })

	local onClose2
	if FFlagLuaAppEdpBottomSheetPeekViewEvents then
		onClose2 = onClose
	elseif shouldMountAsFullView then
		onClose2 = onBack
	else
		onClose2 = onClose
	end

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

	if universeId == nil then
		return nil
	end

	return React.createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ref = ref3,
	}, {
		SheetProvider = state and React.createElement(OverlayProvider, { gui = state }, {
			TopBar = if FFlagEnableExperienceDetailsBottomSheetTopBar
				then React.createElement(ExperienceDetailsBottomSheetTopBar, {
					tokens = tokens,
					navigation = navigation,
					deviceInsets = deviceInsets,
					topBarHeight = topBarHeight,
					briefH = snapPoints[1],
					fullH = snapPoints[2],
					overlayFrame = state,
					sheetContentRef = ref,
					shouldMountAsFullView = shouldMountAsFullView,
					onBack = onBack,
					onClose = onClose,
				})
				else nil,

			SheetRoot = React.createElement(Sheet.Root, {
				isOpen = true,
				onClose = onClose2,
				snapPoints = snapPoints,
				defaultSnapPointIndex = defaultSnapPointIndex,
				onSnapPointChanged = if FFlagLuaAppEdpBottomSheetPeekViewEvents then callback else nil,
				testId = "--experience-details-bottom-sheet",
			}, {
				Content = React.createElement(Sheet.Content, {
					isContentFullBleed = true,
					scrollingFrameRef = ref2,
					ref = if FFlagEnableExperienceDetailsBottomSheetTopBar then ref else nil,
				}, {
					ContentWrapper = React.createElement(Foundation.View, {
						ref = if FFlagSduiContainerQueries then publishContainerWidth else nil,
						tag = "col size-full-0 auto-y",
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
							scrollingFrameRef = ref2,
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
				}),
				Actions = React.createElement(Sheet.Actions, {}, {
					ActionBarWrapper = React.createElement(Foundation.View, {
						tag = "col size-full-0 auto-y",
						padding = UDim.new(0, -tokens.Margin.Small),
					}, {
						ActionBar = if FFlagSduiEdpPersistentActionBarPlayButton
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
					}),
				}),
			}),
		}) or nil,
	})
end

return React.memo(ExperienceDetailsBottomSheet)