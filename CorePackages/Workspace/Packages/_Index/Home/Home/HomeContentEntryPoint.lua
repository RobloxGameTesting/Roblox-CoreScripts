local AppLifecycleObserverService = game:GetService("AppLifecycleObserverService")
local ExperienceService = game:GetService("ExperienceService")

local Home = script:FindFirstAncestor("Home")
local parent = Home.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useSponsoredAdViewabilityDetector = require(parent.SponsoredAdViewability).useSponsoredAdViewabilityDetector
local Navigation = require(parent.Navigation)
local AppPage = require(parent.RobloxAppEnums).AppPage
local Responsive = require(parent.Responsive)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiPageWrapperEntryPoint = SduiSharedUtilities.SduiPageWrapperEntryPoint
local usePageScopeRef = SduiSharedUtilities.usePageScopeRef
local useEntrySurfacing = SduiSharedUtilities.useEntrySurfacing
local VideoUtils = require(parent.VideoUtils)

local refreshHomePage = require(Home.refreshHomePage)
local fetchHomePage = require(Home.fetchHomePage)
local useHomeCollectionLayoutSync = require(Home.useHomeCollectionLayoutSync)
local useHomeStartupSnapshot = require(Home.useHomeStartupSnapshot)
local HomeConstants = require(Home.HomeConstants)
local HomePageSession = require(Home.HomePageSession)
local FFlagLuaAppAddHomeExtraTopPadding = require(parent.SharedFlags).FFlagLuaAppAddHomeExtraTopPadding
local FFlagLuaAppOneByTwoHoverIdleAutoplay = require(parent.SharedFlags).FFlagLuaAppOneByTwoHoverIdleAutoplay

local FFlagLuaAppSduiSuppressVideoDetectorDuringScroll = require(parent.SharedFlags).FFlagLuaAppSduiSuppressVideoDetectorDuringScroll
local FFlagSduiDismissPromptPageScope = require(parent.SharedFlags).FFlagSduiDismissPromptPageScope
local FFlagAppPageShellScrollToTopFocus = require(parent.SharedFlags).FFlagAppPageShellScrollToTopFocus
local FFlagAppPageShellScrollTelemetry = require(parent.SharedFlags).FFlagAppPageShellScrollTelemetry

local FFlagHomePageRefetchOnDataHydrationAccountReset = require(parent.SharedFlags).FFlagHomePageRefetchOnDataHydrationAccountReset
local FFlagLuaAppSduiHomeSponsoredAdViewability = require(Home.Flags.FFlagLuaAppSduiHomeSponsoredAdViewability)
local FFlagSduiHomeStartupSnapshot = require(parent.SharedFlags).FFlagSduiHomeStartupSnapshot

local function getFromPropsOrNavigationParams(props, key: string) -- 1 equivalent call inferred from this helper
	return props[key] or props.navigation and props.navigation.getParam(key)
end

local function getCommittedHomeSessionId(p)
	local result = HomePageSession:GetCommittedSignal()(p)
	return if result then result.sessionId else nil
end

local function HomeContentEntryPoint(props)
	local configKey = HomeConstants.ConfigKey
	local sum
	if FFlagLuaAppAddHomeExtraTopPadding then
		local entrySurfacing = useEntrySurfacing(configKey, HomeConstants.ContentIdentifier, "fullPage")
		local contentTopPadding = entrySurfacing and entrySurfacing.contentTopPadding or 0
		sum = (props.feedTopMargin or 0) + contentTopPadding
	end

	if FFlagSduiDismissPromptPageScope then
		usePageScopeRef(configKey)
	end
	local pageTimer = getFromPropsOrNavigationParams(props, "pageTimer") -- inferred equivalent call
	local pageTimer2 = React.useMemo(function()
		return pageTimer or SduiSharedUtilities.SduiLoadTimer.createLoadTimer(AppPage.Home)
	end, { configKey, pageTimer })

	local dataHydrationAccountGeneration
	if FFlagHomePageRefetchOnDataHydrationAccountReset then
		dataHydrationAccountGeneration = SduiSharedUtilities.useDataHydrationAccountGeneration()
	end

	React.useEffect(
		function()
			fetchHomePage(pageTimer2)
		end,
		{
			configKey,
			pageTimer2,
			if FFlagHomePageRefetchOnDataHydrationAccountReset then dataHydrationAccountGeneration else nil,
		}
	)

	React.useEffect(function()
		return require(Home.getHomePageAutoRefreshStore)(false).start()
	end, {})

	useHomeCollectionLayoutSync()

	local videoPlaybackContext

	if FFlagLuaAppOneByTwoHoverIdleAutoplay then
		local preferredInput = Responsive.usePreferredInput()
		local isPointer = preferredInput == Responsive.Input.Pointer

		local playbackDetectionMethod = VideoUtils.getPlaybackDetectionMethod(preferredInput, isPointer)

		videoPlaybackContext = VideoUtils.useFeedVideoPlaybackContext(nil, nil, playbackDetectionMethod)
	else
		local preferredInput = Responsive.usePreferredInput()
		local isTouch = preferredInput == Responsive.Input.Touch

		videoPlaybackContext = React.useMemo(function()
			return VideoUtils.FeedVideoPlaybackContext.new(isTouch)
		end, { isTouch })
	end

	local setState
	if FFlagLuaAppSduiHomeSponsoredAdViewability then
		local state
		state, setState = React.useState(nil)
		local signalState = SignalsReact.useSignalState(getCommittedHomeSessionId)
		useSponsoredAdViewabilityDetector(state, signalState, AppLifecycleObserverService)
	end

	local callback
	if FFlagSduiHomeStartupSnapshot then
		local state, setState2 = React.useState(nil)

		useHomeStartupSnapshot(state, props.navigation)
		callback = React.useCallback(function(p)
			setState2(p)
			if setState then
				setState(p)
			end
		end, { setState })
	end

	if FFlagLuaAppSduiSuppressVideoDetectorDuringScroll then
		local isTouch = Responsive.usePreferredInput() == Responsive.Input.Touch

		local viewportVideoAutoplayController =
			if videoPlaybackContext then videoPlaybackContext.viewportVideoAutoplayController else nil

		React.useEffect(function()
			if not viewportVideoAutoplayController then
				return nil
			end
			viewportVideoAutoplayController:setSuppressDetectorsDuringScroll(isTouch)
			if not isTouch then
				return nil
			end

			local onHideConnection = AppLifecycleObserverService.OnHide:Connect(function()
				viewportVideoAutoplayController:reset(VideoUtils.AnalyticsEnums.VideoEndReason.AppBackgrounded)
			end)
			local connection = ExperienceService:RegisterForExperienceJoin(function()
				viewportVideoAutoplayController:reset(VideoUtils.AnalyticsEnums.VideoEndReason.ExperienceLaunched)
			end)

			return function()
				onHideConnection:Disconnect()
				connection:Disconnect()
			end
		end, { viewportVideoAutoplayController, isTouch })
	end

	return React.createElement(SduiPageWrapperEntryPoint, {
		ref = if FFlagSduiHomeStartupSnapshot then callback
			elseif FFlagLuaAppSduiHomeSponsoredAdViewability then setState
			else nil,

		appPage = AppPage.Home,
		configKey = configKey,
		contentIdentifier = HomeConstants.ContentIdentifier,
		pageTimer = pageTimer2,
		refresh = refreshHomePage,
		scrollPerformanceIntervalName = FFlagAppPageShellScrollTelemetry and "LuaApp_Home_Scroll" or nil,
		pageTopPadding = props.pageTopPadding,
		feedTopMargin = if FFlagLuaAppAddHomeExtraTopPadding then sum else props.feedTopMargin,
		stickyTopPadding = props.feedTopMargin,
		scrollAway = props.scrollAway,
		videoPlaybackContext = videoPlaybackContext,
		handleBackButton = if FFlagAppPageShellScrollToTopFocus then false else nil,
		defaultFocusRef = if FFlagAppPageShellScrollToTopFocus then props.defaultFocusRef else nil,
		backgroundStyle = props.backgroundStyle,
		stickyBackgroundStyle = props.stickyBackgroundStyle,
	})
end

return React.memo(HomeContentEntryPoint)