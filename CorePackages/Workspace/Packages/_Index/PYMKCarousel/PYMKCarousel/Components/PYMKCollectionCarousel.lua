local PYMKCarousel = script:FindFirstAncestor("PYMKCarousel")

local dependencies = require(PYMKCarousel.dependencies)
local useSelector = dependencies.Hooks.useSelector
local RoduxFriends = dependencies.RoduxFriends
local RecommendationContextType = RoduxFriends.Enums.RecommendationContextType

local parent = PYMKCarousel.Parent

local React = require(parent.React)
local SocialStopwatch = require(parent.SocialStopwatch)
local tutils = require(parent.tutils)
local CollectionViews = require(parent.CollectionViews)
local useCollectionImpressionsSignal = CollectionViews.useCollectionImpressionsSignal
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local InputHandlers = require(parent.InputHandlers)
local useThrottledCallback = require(parent.RoactUtils).Hooks.useThrottledCallback
local Dash = require(parent.Dash)

local Impressions = require(parent.Impressions)
local ScreenSizeImpressionsTracker = Impressions.ScreenSizeImpressionsTracker
local FrameBoundsImpressionsTracker = Impressions.FrameBoundsImpressionsTracker

local Analytics = require(PYMKCarousel.Analytics)
local BtnValues = Analytics.BtnValues
local EventNames = Analytics.EventNames
local useUserSeenEvent = Analytics.useUserSeenEvent
local useUserSeenCollectionEvent = Analytics.useUserSeenCollectionEvent
local AnalyticsTypes = require(PYMKCarousel.Analytics.AnalyticsTypes)

local UserList = require(parent.UserList)
local HorizontalUserList = UserList.HorizontalUserList.HorizontalUserList
local ContactsContext = UserList.ContactsContext

local usePYMKCarouselItemList = require(PYMKCarousel.Components.PYMKCarouselComponent.usePYMKCarouselItemList)
local getPYMKSortedRecommendationIds = require(PYMKCarousel.installReducer.Selectors.getPYMKSortedRecommendationIds)
local useCallbackWhenVisible = require(PYMKCarousel.Components.useCallbackWhenVisible)

local usePYMKCarouselUserEntitiesList = require(PYMKCarousel.Components.PYMKCarouselComponent.usePYMKCarouselUserEntitiesList)
local useContactsContext = require(PYMKCarousel.Components.PYMKCarouselComponent.useContactsContext)
local PYMKUser = require(PYMKCarousel.Components.PYMKUser)
local DirectRecommendationTypes = require(PYMKCarousel.Common.DirectRecommendationTypes)

local FFlagLuaAppUseFrameBoundsImpressions = require(parent.SharedFlags).FFlagLuaAppUseFrameBoundsImpressions
local FFlagPYMKCarouselStableSelectors = require(PYMKCarousel.Flags.FFlagPYMKCarouselStableSelectors)
local FFlagLuaAppPYMKSendUserSeenCollection = require(parent.SharedFlags).FFlagLuaAppPYMKSendUserSeenCollection

local FFlagLuaAppUserSeenCollectionUnifiedFields = require(parent.SharedFlags).FFlagLuaAppUserSeenCollectionUnifiedFields
local FFlagLuaAppEnableSduiHomePage = require(parent.SharedFlags).FFlagLuaAppEnableSduiHomePage
local FFlagPymkCarouselExtendProps = require(parent.SharedFlags).FFlagPymkCarouselExtendProps
local FFlagProfilePlatformSeededPymk = require(parent.SharedFlags).FFlagProfilePlatformSeededPymk

local HttpService = if FFlagPymkCarouselExtendProps then game:GetService("HttpService") else nil

local FFlagPYMKCarouselSettingsMenuEnabled = require(PYMKCarousel.Flags.FFlagPYMKCarouselSettingsMenuEnabled)

local Foundation = require(parent.Foundation)

local SocialCommon = require(parent.SocialCommon)
local useGetPersonalizationSettingItem = SocialCommon.Hooks.useGetPersonalizationSettingItem
local SocialPersonalizationSurfaceKeys = SocialCommon.Enums.SocialPersonalizationSurfaceKeys

local refreshCount = 0

local Home_PeopleYouMayKnow = SocialPersonalizationSurfaceKeys.Home_PeopleYouMayKnow

local function openPersonalizationSettings(surfaceKey: string)
	local AccountSettingsEntryPoints = require(parent.AccountSettingsEntryPoints)
	AccountSettingsEntryPoints.openAccountSettings(AccountSettingsEntryPoints.Page.PersonalizedRecommendations, {
		surfaceKey = surfaceKey,
	})
end

local v = { [Enum.KeyCode.ButtonX] = FocusNavigationEventNameEnum.SeeAll }

local defineFastInt = game:DefineFastInt("HomePagePYMKPresenceFetchThrottleInterval", 60)

local function buildDirectRecommendationOverrides(recommendations)
	local recommendationIds = {}
	local recommendationsById = {}
	for absolutePosition, recommendation in recommendations do
		local recommendationContextType = RecommendationContextType.fromRawValue(recommendation.contextType)
			or RecommendationContextType.None
		local v = {
			id = recommendation.id,
			rank = recommendation.rank,
			contextType = recommendationContextType,
			mutualFriendsCount = recommendation.mutualFriendsCount,
			hasIncomingFriendRequest = recommendation.hasIncomingFriendRequest,
			entityDisplayName = recommendation.entityDisplayName,
			thumbnailEntities = recommendation.thumbnailEntities,
			absolutePosition = absolutePosition,
			recommendationRank = recommendation.rank,
			recommendationContextType = recommendationContextType,
		}
		table.insert(recommendationIds, v)
		recommendationsById[recommendation.id] = v
	end
	return {
		recommendationIds = recommendationIds,
		recommendationsById = recommendationsById,
	}
end

local function PYMKCollectionCarousel(props)
	local getPersonalizationSettingItem = if FFlagPYMKCarouselSettingsMenuEnabled
		then useGetPersonalizationSettingItem({
			surfaceKey = props.personalizationSettingsSurfaceKey or Home_PeopleYouMayKnow,
			openPersonalizationSettings = openPersonalizationSettings,
		})
		else nil

	local v2 = if FFlagPYMKCarouselSettingsMenuEnabled
		then React.useMemo(function()
			return if getPersonalizationSettingItem then { getPersonalizationSettingItem } else nil
		end, { getPersonalizationSettingItem })
		else nil

	local ref = React.useRef(nil)

	local impressionsTag = "PYMKCollectionCarousel"
	if FFlagPymkCarouselExtendProps then
		impressionsTag = React.useMemo(function()
			return `PYMKCollectionCarousel{HttpService:GenerateGUID(false)}`
		end, {})
	end

	local scrollViewPositionChangedSignal, v3 = useCollectionImpressionsSignal(props.scrollViewPositionChangedSignal)

	local recommendationIds
	local recommendationsById
	if FFlagLuaAppEnableSduiHomePage then
		local directRecommendationOverrides = React.useMemo(function()
			return buildDirectRecommendationOverrides(props.recommendations or {})
		end, { props.recommendations })

		recommendationIds = directRecommendationOverrides.recommendationIds

		recommendationsById = directRecommendationOverrides.recommendationsById
	elseif FFlagPymkCarouselExtendProps then
		recommendationIds = useSelector(function(p)
			local localUserId = p.LocalUserId
			return getPYMKSortedRecommendationIds(localUserId)(p)
		end, if FFlagPYMKCarouselStableSelectors then tutils.deepEqual else tutils.shallowEqual)

		local directRecommendationOverrides = React.useMemo(function()
			return buildDirectRecommendationOverrides(props.recommendations or {})
		end, { props.recommendations })

		if props.recommendations then
			recommendationIds = directRecommendationOverrides.recommendationIds
			recommendationsById = directRecommendationOverrides.recommendationsById
		end
	else
		recommendationIds = useSelector(function(p)
			local localUserId = p.LocalUserId
			return getPYMKSortedRecommendationIds(localUserId)(p)
		end, if FFlagPYMKCarouselStableSelectors then tutils.deepEqual else tutils.shallowEqual)
	end

	local len = recommendationIds and #recommendationIds or 0
	local recommendationSessionId = props.recommendationSessionId
	local fireAnalyticsEvent = props.fireAnalyticsEvent

	local pymkCarouselItemList = usePYMKCarouselItemList({
		recommendationIds = recommendationIds,
		recommendationCount = len,
		findFriendsTileEnabled = props.findFriendsTileEnabled,
		seeAllTileEnabled = props.seeAllTileEnabled,
	})
	local result
	if FFlagLuaAppPYMKSendUserSeenCollection then
		result = React.useMemo(function()
			return Dash.filter(pymkCarouselItemList, function(pymkCarouselItem)
				return not pymkCarouselItem.isButtonTile and not pymkCarouselItem.isTooltip
			end)
		end, { pymkCarouselItemList })
	end

	React.useLayoutEffect(function()
		SocialStopwatch.Stopwatch.start(SocialStopwatch.Events.PYMKCarouselLoaded)
		return function()
			if SocialStopwatch.Stopwatch.get(SocialStopwatch.Events.PYMKCarouselLoaded) then
				SocialStopwatch.Stopwatch.stop(SocialStopwatch.Events.PYMKCarouselLoaded)
			end
		end
	end, { recommendationSessionId })

	local dataUpdatedTimestamp, setDataUpdatedTimestamp = React.useState(os.clock())
	local forceFetchUserPresence, setForceFetchUserPresence = React.useState(0)

	local callback = useThrottledCallback(function()
		setForceFetchUserPresence(forceFetchUserPresence + 1)
	end, defineFastInt)

	useCallbackWhenVisible({
		elementRef = ref,
		scrollViewPositionChangedSignal = props.scrollViewPositionChangedSignal,
		callback = callback,
	})

	React.useEffect(
		function()
			fireAnalyticsEvent(EventNames.CarouselLoadedWithUsers, {
				recommendationCount = len,
				refreshCount = refreshCount,
				findFriendsTileEnabled = props.findFriendsTileEnabled,
			})
			refreshCount += 1
			setDataUpdatedTimestamp(os.clock())
		end,
		{
			recommendationSessionId,
			len,
		}
	)

	if FFlagPymkCarouselExtendProps then
		local flag = len > 0
		React.useEffect(function()
			if flag and props.onRecommendationsShown then
				props.onRecommendationsShown()
			end
		end, { flag, props.onRecommendationsShown })
	end

	local onTitleActivated = React.useCallback(function()
		fireAnalyticsEvent(EventNames.CarouselGenericTileClicked, { btn = BtnValues.SeeAll.rawValue() })
		props.goToAddFriendsPage(false)
	end, { props.goToAddFriendsPage, fireAnalyticsEvent })

	local userSeenEvent = useUserSeenEvent(fireAnalyticsEvent)
	local userSeenCollectionEvent
	if FFlagLuaAppPYMKSendUserSeenCollection then
		if FFlagLuaAppUserSeenCollectionUnifiedFields then
			userSeenCollectionEvent = useUserSeenCollectionEvent(fireAnalyticsEvent, {
				collectionId = if props.sortAnalyticsData then props.sortAnalyticsData.sortId else nil,
				collectionPosition = if props.sortAnalyticsData then props.sortAnalyticsData.sortIndex else nil,
				feedRowNumber = if props.sortAnalyticsData then props.sortAnalyticsData.startRow else nil,
				totalNumberOfItems = len,
			})
		else
			userSeenCollectionEvent = useUserSeenCollectionEvent(fireAnalyticsEvent)
		end
	end

	local sendImpressions = React.useCallback(
		function(items)
			local changed = {}
			for _, item in items do
				if FFlagLuaAppPYMKSendUserSeenCollection then
					local entry = result[item]
					if entry and entry.id then
						userSeenCollectionEvent.addTileToCollection(entry.id, item, entry)
					end
				end
				table.insert(changed, { item = pymkCarouselItemList[item] })
			end
			if #userSeenEvent > 0 then
				userSeenEvent[1].onViewableItemsChanged({ changed = changed })
			end
		end,
		{
			userSeenEvent,
			pymkCarouselItemList,
			if FFlagLuaAppPYMKSendUserSeenCollection then result else nil,
			if FFlagLuaAppPYMKSendUserSeenCollection then userSeenCollectionEvent else nil,
		}
	)

	local result2 = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.SeeAll] = {
				handler = InputHandlers.onRelease(onTitleActivated),
			},
		}
	end, { onTitleActivated })

	local eventMap = ReactFocusNavigation.useEventMap(v)

	local eventHandlerMap = ReactFocusNavigation.useEventHandlerMap(result2, eventMap)

	React.useEffect(function()
		if eventHandlerMap and ref then
			eventHandlerMap(ref.current)
		end
		return function()
			eventHandlerMap(nil)
		end
	end, { eventHandlerMap, ref, ref and ref.current })

	local entities = usePYMKCarouselUserEntitiesList(pymkCarouselItemList)
	local contactsContext = useContactsContext(
		pymkCarouselItemList,
		if FFlagPymkCarouselExtendProps or FFlagLuaAppEnableSduiHomePage then recommendationsById else nil
	)

	local renderRow = React.useCallback(
		function(createRow, entity, absolutePosition)
			return React.createElement(PYMKUser, {
				createRow = createRow,
				entity = entity,
				showToast = props.showToast,
				fireAnalyticsEvent = fireAnalyticsEvent,
				absolutePosition = absolutePosition,
				recommendationSessionId = props.recommendationSessionId,
				openProfilePeekView = props.openProfilePeekView,
				impressionsTag = impressionsTag,
				forceFetchUserPresence = forceFetchUserPresence,
				recommendation = if (FFlagPymkCarouselExtendProps or FFlagLuaAppEnableSduiHomePage) and recommendationsById
					then recommendationsById[tostring(entity.id)]
					else nil,

				analyticsSurface = if FFlagPymkCarouselExtendProps then props.analyticsSurface else nil,
				seedUserDisplayName = if FFlagProfilePlatformSeededPymk then props.seedUserDisplayName else nil,
			})
		end,
		{
			props.showToast,
			fireAnalyticsEvent,
			props.recommendationSessionId,
			props.openProfilePeekView,
			forceFetchUserPresence,
			if FFlagPymkCarouselExtendProps or FFlagLuaAppEnableSduiHomePage then recommendationsById else nil,
			if FFlagPymkCarouselExtendProps then props.analyticsSurface else nil,
			if FFlagProfilePlatformSeededPymk then props.seedUserDisplayName else nil,
			if FFlagPymkCarouselExtendProps then impressionsTag else nil,
		}
	)

	if #pymkCarouselItemList == 0 then
		return nil
	end

	return React.createElement(React.Fragment, nil, {
		ContactsContextProvider = React.createElement(ContactsContext.Provider, {
			value = contactsContext,
		}, {
			PYMKCarousel = React.createElement(HorizontalUserList, {
				entities = entities,
				renderRow = renderRow,
				header = {
					title = props.carouselTitle,
					onTitleActivated = onTitleActivated,
					menuItems = if FFlagPYMKCarouselSettingsMenuEnabled then v2 else nil,
				},
				collectionCarouselConfigs = {
					onViewableItemsChanged = v3,
					onChangeCanvasPosition = v3,
				},
				listConfigs = {
					showSubtitle = false,
					textTruncation = if FFlagProfilePlatformSeededPymk then Enum.TextTruncate.SplitWord else nil,
				},
				scrollingFrameRef = ref,
				appCompositionEnabled = props.appCompositionEnabled,
			}),
		}),
		ScreenSizeImpressionsTracker = React.createElement(
			if FFlagLuaAppUseFrameBoundsImpressions then FrameBoundsImpressionsTracker else ScreenSizeImpressionsTracker,
			{
				pageContext = props.pageContext,
				parentRef = ref,
				impressionsTag = impressionsTag,
				scrollViewPositionChangedSignal = scrollViewPositionChangedSignal,
				sendImpressions = sendImpressions,
				dataUpdatedTimestamp = dataUpdatedTimestamp,
			}
		),
	})
end

return React.memo(PYMKCollectionCarousel)