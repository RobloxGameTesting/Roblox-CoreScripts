local PYMKCarousel = script:FindFirstAncestor("PYMKCarousel")
local parent = PYMKCarousel.Parent

local dependencies = require(PYMKCarousel.dependencies)

local React = dependencies.React
local RobloxAppHooks = require(parent.RobloxAppHooks)
local SharedFlags = require(parent.SharedFlags)

local useSelector = dependencies.Hooks.useSelector
local useLocalUserId = RobloxAppHooks.useLocalUserId

local setupFireEvent = require(PYMKCarousel.Analytics).setupFireEvent
local getSessionIdByKey = dependencies.RoduxAnalytics.Selectors.getSessionIdByKey
local RECOMMENDATION_SESSION_ID_KEY = require(PYMKCarousel.Common.Constants).RECOMMENDATION_SESSION_ID_KEY
local HomepagePYMKCarouselSourceName = require(PYMKCarousel.Common.Constants).HomepagePYMKCarouselSourceName

local PYMKCollectionCarousel = require(PYMKCarousel.Components.PYMKCollectionCarousel)

local AnalyticsTypes = require(PYMKCarousel.Analytics.AnalyticsTypes)
local DirectRecommendationTypes = require(PYMKCarousel.Common.DirectRecommendationTypes)

local FFlagLuaAppUserSeenCollectionUnifiedFields = SharedFlags.FFlagLuaAppUserSeenCollectionUnifiedFields
local FFlagLuaAppEnableSduiHomePage = SharedFlags.FFlagLuaAppEnableSduiHomePage
local FFlagPymkCarouselExtendProps = SharedFlags.FFlagPymkCarouselExtendProps
local FFlagProfilePlatformSeededPymk = SharedFlags.FFlagProfilePlatformSeededPymk
local FFlagPYMKCarouselSettingsMenuEnabled = require(PYMKCarousel.Flags.FFlagPYMKCarouselSettingsMenuEnabled)

local function PYMKCarouselEntryPoint(props)
	local uid = useLocalUserId()

	local recommendationSessionId

	if FFlagLuaAppEnableSduiHomePage then
		recommendationSessionId = props.recommendationSessionId
	elseif FFlagPymkCarouselExtendProps then
		recommendationSessionId = useSelector(function(p)
			return getSessionIdByKey(p)(RECOMMENDATION_SESSION_ID_KEY)
		end)
		if props.recommendations then
			recommendationSessionId = props.recommendationSessionId
		end
	else
		recommendationSessionId = useSelector(function(p)
			return getSessionIdByKey(p)(RECOMMENDATION_SESSION_ID_KEY)
		end)
	end

	local fireAnalyticsEvent = React.useMemo(
		function()
			return setupFireEvent({
				infoForAllEvents = {
					uid = uid,
					recommendationSessionId = recommendationSessionId,
					sortIndex = props.sortAnalyticsData.sortIndex,
					sortId = props.sortAnalyticsData.sortId,
					appPage = props.sortAnalyticsData.appPage,
					rowNumber = 1,

					feedRowNumber = props.sortAnalyticsData.startRow,
					source = if FFlagPymkCarouselExtendProps
						then (if props.analyticsSurface then props.analyticsSurface.source else HomepagePYMKCarouselSourceName)
						else nil,
				},

				analytics = {
					Diag = props.diagService,
					EventStream = props.eventIngestService,
				},
				context = if FFlagPymkCarouselExtendProps
					then (if props.analyticsSurface then props.analyticsSurface.context else nil)
					else nil,
			})
		end,
		{
			uid,
			recommendationSessionId,
			props.sortAnalyticsData,
			if FFlagPymkCarouselExtendProps then props.analyticsSurface else nil,
		}
	)

	if not uid then
		return nil
	end

	if recommendationSessionId or props.findFriendsTileEnabled then
		return React.createElement(PYMKCollectionCarousel, {
			findFriendsTileEnabled = props.findFriendsTileEnabled,
			seeAllTileEnabled = props.seeAllTileEnabled,

			recommendationSessionId = recommendationSessionId,
			carouselTitle = props.carouselTitle,
			sideMargin = props.sideMargin,
			openProfilePeekView = props.openProfilePeekView,
			showToast = props.showToast,
			goToAddFriendsPage = props.goToAddFriendsPage,
			shouldShowContactImporterBadge = props.shouldShowContactImporterBadge,
			pageContext = props.pageContext,
			scrollViewPositionChangedSignal = props.scrollViewPositionChangedSignal,
			fireAnalyticsEvent = fireAnalyticsEvent,
			appCompositionEnabled = props.appCompositionEnabled,
			sortAnalyticsData = if FFlagLuaAppUserSeenCollectionUnifiedFields then props.sortAnalyticsData else nil,

			recommendations =
				if FFlagPymkCarouselExtendProps or FFlagLuaAppEnableSduiHomePage then props.recommendations else nil,

			onRecommendationsShown = if FFlagPymkCarouselExtendProps then props.onRecommendationsShown else nil,
			analyticsSurface = if FFlagPymkCarouselExtendProps then props.analyticsSurface else nil,
			seedUserDisplayName = if FFlagProfilePlatformSeededPymk then props.seedUserDisplayName else nil,
			personalizationSettingsSurfaceKey =
				if FFlagPYMKCarouselSettingsMenuEnabled then props.personalizationSettingsSurfaceKey else nil,
		})
	end

	return nil
end

return PYMKCarouselEntryPoint