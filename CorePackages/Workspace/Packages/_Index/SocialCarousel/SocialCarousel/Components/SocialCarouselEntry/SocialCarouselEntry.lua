local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)

local AppEventIngestService = require(parent.RoactServiceTags).AppEventIngestService
local RoactAnalytics = require(parent.RoactServiceTags).RoactAnalytics
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local useThrottledCallback = RoactUtils.Hooks.useThrottledCallback

local Enums = require(SocialCarousel.Common.Enums)

local SocialCarouselContext = require(SocialCarousel.Contexts.SocialCarouselContext)
local useSocialCarouselList = require(SocialCarousel.Hooks.useSocialCarouselList)
local useFriendRequestPresencePolling = require(SocialCarousel.Hooks.useFriendRequestPresencePolling)
local useSocialCarouselUnifiedLogging = require(SocialCarousel.Analytics.useSocialCarouselUnifiedLogging)
local useSocialCarouselAnalytics = require(SocialCarousel.Analytics.useSocialCarouselAnalytics)
local useSocialCarouselLoadTimer = require(SocialCarousel.Analytics.useSocialCarouselLoadTimer)

local AnalyticsTypes = require(SocialCarousel.Analytics.AnalyticsTypes)

local defineFastInt = game:DefineFastInt("FriendCarouselRefreshThrottleInterval", 3)
local FFlagSocialCarouselShareQREnabled = require(parent.SharedFlags).FFlagSocialCarouselShareQREnabled
local FFlagMobileGameJoinCardVideo = require(parent.SharedFlags).FFlagMobileGameJoinCardVideo
local FFlagSocialCarouselBuildPresence = require(parent.SharedFlags).FFlagSocialCarouselBuildPresence
local FFlagSocialCarouselInGameTitleMarquee = require(parent.SharedFlags).FFlagSocialCarouselInGameTitleMarquee
local FFlagShowRequestsInCarouselForAllUsers = require(parent.SharedFlags).FFlagShowRequestsInCarouselForAllUsers

local Carousel = require(SocialCarousel.Components.Carousel)

local function SocialCarouselEntry(props)
	local appAnalytics = useRoactService(RoactAnalytics)
	local eventIngest = useRoactService(AppEventIngestService)
	local socialCarouselAnalytics = useSocialCarouselAnalytics()
	local socialCarouselLoadTimer = useSocialCarouselLoadTimer(socialCarouselAnalytics.reportLoadingEvent)
	local ref = React.useRef(os.clock())
	local socialCarouselList = useSocialCarouselList(props.roduxKey, props.customTileList)
	local ref2 = if FFlagShowRequestsInCarouselForAllUsers then React.useRef(nil) else nil
	if FFlagShowRequestsInCarouselForAllUsers then
		useFriendRequestPresencePolling(
			socialCarouselList.friendRequests or {},
			props.refreshSignal,
			if props.unifiedLogging then props.unifiedLogging.scrollViewPositionChangedSignal else nil,
			ref2
		)
	end

	local openGameJoinCardUserId, setOpenGameJoinCardUserId = React.useState(nil)
	local state, setState
	if FFlagSocialCarouselBuildPresence then
		state, setState = React.useState(nil)
	end

	local ref3 = React.useRef(nil)
	local ref4
	if FFlagSocialCarouselInGameTitleMarquee then
		ref4 = React.useRef(nil)
	end
	local callback = React.useCallback(function(callback)
		local current = if typeof(callback) == "function" then callback(ref3.current) else callback
		ref3.current = current
		setOpenGameJoinCardUserId(current)
	end, { setOpenGameJoinCardUserId })
	local unifiedLogging = useSocialCarouselUnifiedLogging(
		appAnalytics,
		eventIngest,
		props.unifiedLogging,
		socialCarouselList,
		ref
	)

	local throttledCallback = useThrottledCallback(function()
		socialCarouselList.refreshFriendsList()
	end, defineFastInt)

	React.useEffect(function()
		if not props.refreshSignal then
			return
		end

		props.refreshSignal:connect(throttledCallback)
	end, { props.refreshSignal })

	return React.createElement(SocialCarouselContext.Provider, {
		value = {
			eventIngest = eventIngest,
			appAnalytics = appAnalytics,
			hideCarouselHeader = props.hideCarouselHeader,
			openGameJoinCardUserId = openGameJoinCardUserId,
			joinPopoverUserIdRef = if FFlagSocialCarouselInGameTitleMarquee then ref3 else nil,
			joinSheetUserIdRef = if FFlagSocialCarouselInGameTitleMarquee then ref4 else nil,
			setOpenGameJoinCardUserId =
				if FFlagSocialCarouselInGameTitleMarquee then callback else setOpenGameJoinCardUserId,

			openBuildCardUserId = if FFlagSocialCarouselBuildPresence then state else nil,
			setOpenBuildCardUserId = if FFlagSocialCarouselBuildPresence then setState else nil,
			unifiedLogging = unifiedLogging,
			sortAnalyticsData = props.sortAnalyticsData,
			friendRequestCount = socialCarouselList.friendRequestCount,
			recommendationCount = socialCarouselList.recommendationCount,
			friendCount = socialCarouselList.friendCount,
			tiles = socialCarouselList.tiles,
			isLoading = socialCarouselList.isLoading,
			onSuccessfulRender = socialCarouselLoadTimer.onSuccessfulRender,
			selectionOrderBase = props.selectionOrderBase,
			source = props.source,
			navigateToQRCodePage = if FFlagSocialCarouselShareQREnabled then props.navigateToQRCodePage else nil,
			isJoinCardVideoEnabled = if FFlagMobileGameJoinCardVideo then props.isJoinCardVideoEnabled else nil,
			videoPlaybackContext = if FFlagMobileGameJoinCardVideo then props.videoPlaybackContext else nil,
		},
	}, {
		Carousel = React.createElement(Carousel, {
			appCompositionEnabled = props.appCompositionEnabled,
			carouselFrameRef = if FFlagShowRequestsInCarouselForAllUsers then ref2 else nil,
		}),
	})
end

return SocialCarouselEntry