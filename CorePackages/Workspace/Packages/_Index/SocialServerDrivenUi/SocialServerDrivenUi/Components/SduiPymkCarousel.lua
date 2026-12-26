local SocialServerDrivenUi = script:FindFirstAncestor("SocialServerDrivenUi")
local parent = SocialServerDrivenUi.Parent

local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local PYMKCarousel = require(parent.PYMKCarousel)
local FriendsRecommendations = require(parent.DataHydration.FriendsRecommendations)
local FriendRecommendations = FriendsRecommendations.FriendRecommendations

local AppPage = require(parent.RobloxAppEnums).AppPage
local setCurrentToastMessage = require(parent.ToastRodux).Actions.SetCurrentToastMessage
local PymkNavigationBridge = require(SocialServerDrivenUi.System.PymkNavigationBridge)
local normalizeDirectRecommendations = require(SocialServerDrivenUi.Common.normalizeDirectRecommendations)

local FFlagLuaAppEnableSduiHomePage = SharedFlags.FFlagLuaAppEnableSduiHomePage
local FFlagPymkCarouselExtendProps = SharedFlags.FFlagPymkCarouselExtendProps
local FFlagProfilePlatformSeededPymk = SharedFlags.FFlagProfilePlatformSeededPymk

local v = {}

local function readRecommendationHydration(items, store, p)
	local recommendationHydration = {}

	for _, item in items do
		local data = store.getFriendRecommendation(item.id).data(p)
		if data then
			recommendationHydration[item.id] = data
		end
	end

	return recommendationHydration
end

local function SduiPymkCarousel(props)
	local items = props.items or v
	local analyticsData = props.analyticsContext.analyticsData or {}
	local dependencies = props.sduiContext.dependencies
	local analyticsField = tonumber(SduiCoreSystem.findAnalyticsField("collectionPosition", analyticsData, -1)) or -1
	local startRow = props.startRow or -1

	local store = if FFlagPymkCarouselExtendProps
		then FriendRecommendations.getStore(props.sduiContext.configKey)
		else FriendRecommendations.getStore()

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return normalizeDirectRecommendations(
				items,
				readRecommendationHydration(items, store, p)
			)
		end)
	end, { items, store })
	local signalState = SignalsReact.useSignalState(computed)

	local sortAnalyticsData = React.useMemo(function()
		return {
			sortIndex = analyticsField,
			appPage = props.sduiContext.appPage,
			sortId = props.sortId,
			startRow = startRow,
		}
	end, { analyticsField, props.sduiContext.appPage, props.sortId, startRow })

	local openProfilePeekView = React.useCallback(function(p: string, p2)
		PymkNavigationBridge.requestOpenProfile(p, p2)
	end, {})

	local showToast = React.useCallback(function(toastMessage: string)
		dependencies.dispatch(setCurrentToastMessage({ toastMessage = toastMessage }))
	end, { dependencies.dispatch })

	local goToAddFriendsPage = React.useCallback(function(_: boolean?)
		dependencies.getNavigation().navigate(AppPage.CoHubAddConnections)
	end, { dependencies.getNavigation })

	return React.createElement(PYMKCarousel.PYMKCarouselEntryPoint, {
		key = props.recommendationRequestId,
		carouselTitle = props.title or "",

		recommendations = if FFlagPymkCarouselExtendProps
			then (if FFlagLuaAppEnableSduiHomePage or props.sduiContext.appPage ~= AppPage.Home then signalState else nil)
			else signalState,

		recommendationSessionId = props.recommendationRequestId,
		openProfilePeekView = openProfilePeekView,
		showToast = showToast,
		goToAddFriendsPage = goToAddFriendsPage,
		pageContext = props.sduiContext.appPage,
		scrollViewPositionChangedSignal = props.scrollViewPositionChangedSignal,
		sortAnalyticsData = sortAnalyticsData,
		diagService = dependencies.appAnalytics.Diag,
		eventIngestService = dependencies.eventIngest,
		appCompositionEnabled = props.sduiContext.appCompositionEnabled,
		onRecommendationsShown = if FFlagPymkCarouselExtendProps then props.onRecommendationsShown else nil,
		analyticsSurface = if FFlagPymkCarouselExtendProps then props.analyticsSurface else nil,
		seedUserDisplayName = if FFlagProfilePlatformSeededPymk then props.seedUserDisplayName else nil,
	})
end

return SduiPymkCarousel