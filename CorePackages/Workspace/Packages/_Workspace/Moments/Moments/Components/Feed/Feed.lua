local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Localization = require(parent.Localization)
local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)
local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local useLocalization = Localization.Hooks.useLocalization

local Analytics = MomentsCommon.Analytics
local EventNames = Analytics.EventNames
local fireAnalyticsEvent = Analytics.fireAnalyticsEvent
local MomentsSurfaceLoadManager = MomentsCommon.Performance.MomentsSurfaceLoadManager
local FFlagMomentsPostInsightsIxpEnabled = require(Moments.Flags.FFlagMomentsPostInsightsIxpEnabled)
local FFlagMomentsRemoveDeletedFromProfile = SharedFlags.FFlagMomentsRemoveDeletedFromProfile
local FFlagMomentsOptimisticProfilePending = SharedFlags.FFlagMomentsOptimisticProfilePending
local FFlagMomentsRenderAvatarPostsInFeed = SharedFlags.FFlagMomentsRenderAvatarPostsInFeed
local FFlagMomentsCreatorFollowPreference = require(Moments.Flags.FFlagMomentsCreatorFollowPreference)
local FFlagMomentsCommentLevelEvents = require(Moments.Flags.FFlagMomentsCommentLevelEvents)
local FFlagMomentsDeferAvatarPostsHydration = SharedFlags.FFlagMomentsDeferAvatarPostsHydration
local FFlagMomentsFeedMediaLoadAttemptedEvent = MomentsCommon.Flags.FFlagMomentsFeedMediaLoadAttemptedEvent
local FFlagMomentsComments = SharedFlags.FFlagMomentsComments
local FFlagMomentsCommentDeepLinks = SharedFlags.FFlagMomentsCommentDeepLinks

local getCommentsSheetStore =
	if FFlagMomentsComments then require(Moments.Components.Comments.Sheet.getCommentsSheetStore) else nil

local FFlagMomentsCreatorAnalytics = require(Moments.Flags.FFlagMomentsCreatorAnalytics)

local getPostInsightsPageStore =
	if FFlagMomentsCreatorAnalytics then require(Moments.Components.PostInsights.getPostInsightsPageStore) else nil

local VerticalPager = require(Moments.Components.VerticalPager)

local FeedTypes = require(script.Parent.FeedTypes)
local FeedContext = require(script.Parent.FeedContext)
local FeedStateView = require(script.Parent.FeedStateView)
local createFeedStore = require(script.Parent.createFeedStore)
local feedItemRegistry = require(script.Parent.feedItemRegistry)
local feedTelemetry = require(script.Parent.feedTelemetry)
local getFeedScrollLimit = require(script.Parent.getFeedScrollLimit)
local useFeedTelemetry = require(script.Parent.useFeedTelemetry)
local FeedNavigationBar = require(script.Parent.FeedNavigationBar)
local ImmersiveChromeController = require(script.Parent.ImmersiveChromeController)
local FFlagMomentsContextualMenuFocusNavigation = require(Moments.Flags.FFlagMomentsContextualMenuFocusNavigation)
local FFlagMomentsHideNavBarOnScroll = require(Moments.Flags.FFlagMomentsHideNavBarOnScroll)
local DeletionConfirmationDialog = require(script.Parent.DeletionConfirmationDialog)
local GetImmersiveChromeStore = require(Moments.Stores.GetImmersiveChromeStore)
local FFlagMomentsCommentsCloseOnFeedJump = require(Moments.Flags.FFlagMomentsCommentsCloseOnFeedJump)
local FFlagMomentsFixTappedMomentIndex = require(Moments.Flags.FFlagMomentsFixTappedMomentIndex)
local GetMomentsCapabilities = MomentsCommon.Stores.GetMomentsCapabilities
local useMomentsSession = require(Moments.Stores.GetMomentsStore.MomentsSessionContext).useMomentsSession
local FFlagMomentsSearchInterface = require(Moments.Flags.FFlagMomentsSearchInterface)
local GetToastStore = require(Moments.Stores.GetToastStore)
local GetDeletedMomentsStore = require(Moments.Stores.GetDeletedMomentsStore)
local getExperienceDetailsSheetStore = require(Moments.ExperienceDetailsSheet.Sheet.getExperienceDetailsSheetStore)
local FFlagMomentsParentTimeLimit = MomentsCommon.Flags.FFlagMomentsParentTimeLimit
local deleteMoment = require(Moments.Moderation.deleteMoment)
local logMomentViewBegan = require(Moments.Analytics.logMomentViewBegan)
local FFlagMomentsImpressionPrimaryEntity = require(Moments.Flags.FFlagMomentsImpressionPrimaryEntity)
local useMomentsHost = require(Moments.MomentsHostContext).useMomentsHost
local FFlagMomentsNavigationEvent = require(Moments.Flags.FFlagMomentsNavigationEvent)
local FFlagMomentsEndDwellWhenAppHidden = require(Moments.Flags.FFlagMomentsEndDwellWhenAppHidden)
local FFlagMomentsNotInterested = require(Moments.Flags.FFlagMomentsNotInterested)
local logFeedEndStateReached = require(Moments.Analytics.logFeedEndStateReached)
local makeFeedActionFields = require(Moments.Analytics.makeFeedActionFields)

local MomentMediaCoordinatorProvider = require(script.Parent.Media.MomentMediaCoordinatorProvider)
local SurfaceReadyTracker = require(script.Parent.SurfaceReadyTracker)
local SwipeLatencyTracker = require(script.Parent.SwipeLatencyTracker)

local verticalPager = VerticalPager.VerticalPager

local feedContext = FeedContext.FeedContext

local noopTelemetry = feedTelemetry.createNoopTelemetry()

local v = { deletedToast = "Feature.Moments.Label.PostDeleted" }

local function renderFeedItem(p, p2: number)
	local feedItem = feedItemRegistry[p.kind]
	return if feedItem ~= nil then feedItem.render(p, p2) else nil
end

local function feedItemKey(p, p2: number)
	local feedItem = feedItemRegistry[p.kind]
	local key = if feedItem ~= nil then feedItem.getKey(p) else nil

	return if key ~= nil and key ~= "" then key else tostring(p2)
end

local function feedItemDedupeKey(p)
	local feedItem = feedItemRegistry[p.kind]
	return if feedItem ~= nil then feedItem.getKey(p) else nil
end

local function feedItemAttribution(item, p)
	if FFlagMomentsDeferAvatarPostsHydration and item.kind == "avatarMoment" and item.deferred ~= nil then
		local loadResult = item.deferred.getLoadResult(p)
		if loadResult == nil or loadResult.item == nil then
			return nil
		end
	end
	local feedItem = feedItemRegistry[item.kind]
	return if feedItem ~= nil then feedItem.getAttribution(item) else nil
end

local function withLimitReachedHidden(isLimitReached: boolean, pager)
	if not FFlagMomentsParentTimeLimit then
		return pager
	end
	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Visible = not isLimitReached,
		ZIndex = 1,
	}, { Pager = pager })
end

local function stringOrNil(id): string? -- 2 equivalent calls inferred from this helper
	return if id ~= nil then tostring(id) else nil
end

local function makeMediaLoadEventFields(data, source)
	local recommendationMetadata = data.recommendationMetadata
	return {
		momentId = data.momentId,
		assetId = tostring(data.assetId),
		captureType = data.metadata.captureType.Name,
		creatorId = tostring(data.creatorId),
		itemId = if recommendationMetadata ~= nil then recommendationMetadata.feedItemId else nil,
		tracingId = if recommendationMetadata ~= nil then recommendationMetadata.tracingId else nil,
		recommendationSource = source.recommendationSource or "",
		feedSourceId = source.id or "",
		placeId = stringOrNil(data.metadata.placeId), -- inferred equivalent call
		universeId = stringOrNil(data.metadata.universeId), -- inferred equivalent call
	}
end

local logger
local function getLogger() -- 2 equivalent calls inferred from this helper
	if logger == nil then
		logger = require(parent.Loggers).Logger:new("Moments.Feed")
	end
	return logger
end

local function useNotInterestedSheetActivity(active: boolean) -- 1 equivalent call inferred from this helper
	local state, setState = React.useState(false)
	return active and not state, setState
end

local function Feed(props)
	local source = props.source
	local isActiveFeed = props.active == nil or props.active

	local v2 = if props.playbackActive ~= nil then props.playbackActive else isActiveFeed
	local v3 = props.showNavigationBar == nil or props.showNavigationBar
	local telemetry = props.telemetry or noopTelemetry
	local trackSurfaceLoad = props.trackSurfaceLoad == true
	local coveringOverlay = false
	local signalState = false
	if FFlagMomentsComments and getCommentsSheetStore ~= nil then
		coveringOverlay = SignalsReact.useSignalState(getCommentsSheetStore(false).getIsOpen)

		signalState = SignalsReact.useSignalState(getCommentsSheetStore(false).getIsExpanded)
	end

	local active = isActiveFeed and not coveringOverlay
	local v4 = false
	if FFlagMomentsNotInterested then
		active, v4 = useNotInterestedSheetActivity(active) -- inferred equivalent call
	end

	local signalState2 = false
	if FFlagMomentsCreatorAnalytics and getPostInsightsPageStore ~= nil then
		signalState2 = SignalsReact.useSignalState(getPostInsightsPageStore(false).getIsOpen)
		if signalState2 then
			active = false
		end
	end

	local playbackActive = v2 and not signalState
	if signalState2 then
		playbackActive = false
	end

	local immersiveChromeStore = GetImmersiveChromeStore(false)

	local localization = useLocalization(v)

	local momentsSession = useMomentsSession()
	local toastStore = GetToastStore(false)
	local signalState3 = SignalsReact.useSignalState(momentsSession.getPendingDeletion)

	local feedStore = React.useMemo(function()
		local feedScrollLimit = getFeedScrollLimit(true, true, function()
			return GetMomentsCapabilities(false)
		end)
		return createFeedStore(
			source,
			feedItemDedupeKey,
			trackSurfaceLoad,
			feedScrollLimit,
			if FFlagMomentsParentTimeLimit then require(Moments.Stores.GetMomentsUsageStore)(false) else nil
		)
	end, { source, trackSurfaceLoad })

	local v5 = v2
	React.useEffect(function()
		if not FFlagMomentsParentTimeLimit or not v5 then
			return
		end
		local retainWatching = require(Moments.Stores.GetMomentsUsageStore)(false).retainWatching()
		return function()
			retainWatching()
		end
	end, { v5 })

	local signalState4 = SignalsReact.useSignalState(feedStore.getStatus)
	local isLimitReached = FFlagMomentsParentTimeLimit and signalState4 == "LimitReached"
	if isLimitReached then
		v2 = false
		playbackActive = false
	end

	React.useEffect(function()
		if not isLimitReached then
			return
		end
		getExperienceDetailsSheetStore(false).close()
		if getCommentsSheetStore ~= nil then
			local commentsSheetStore = getCommentsSheetStore(false)
			if commentsSheetStore.getIsOpen(false) then
				commentsSheetStore.close("navigation_hidden")
			end
		end
		if getPostInsightsPageStore ~= nil then
			getPostInsightsPageStore(false).close()
		end
	end, { isLimitReached })

	React.useEffect(function()
		feedStore.loadInitial()
		return function()
			feedStore.dispose()
		end
	end, { feedStore })

	if FFlagMomentsCommentsCloseOnFeedJump and getCommentsSheetStore ~= nil then
		React.useEffect(function()
			if not isActiveFeed then
				return
			end
			local commentsSheetStore = getCommentsSheetStore(false)

			local function getCurrentPosition(p)
				local currentItem = feedStore.pager.getCurrentItem(p)
				if currentItem == nil or currentItem.kind == "skeleton" then
					return nil
				end
				if
					currentItem.kind == "moment"
					or FFlagMomentsRenderAvatarPostsInFeed and currentItem.kind == "avatarMoment"
				then
					local moment = currentItem.moment
					return moment.recommendationMetadata.feedItemId or `moment:{moment.momentId}`
				end
				return `kind:{currentItem.kind}`
			end
			local lastPosition = getCurrentPosition(false)
			return Signals.createEffect(function(p)
				local currentPosition = getCurrentPosition(p)
				if currentPosition == nil or currentPosition == lastPosition then
					return
				end
				local previousPosition = lastPosition
				lastPosition = currentPosition
				if
					previousPosition ~= nil
					and commentsSheetStore.getIsOpen(false)
					and commentsSheetStore.getFeedItemId(false) == previousPosition
				then
					commentsSheetStore.close()
				end
			end)
		end, { isActiveFeed, feedStore })
	end

	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	local ref3 = React.useRef(nil)
	local analytics = React.useMemo(function()
		local functions = {}
		function functions.onTargetCommitted(p: number, p2: number, p3)
			local current = ref2.current
			if current ~= nil then
				current(p, p2, p3)
			end
		end
		if FFlagMomentsNavigationEvent then
			function functions.onUserStep(a: number, b: number)
				local current = ref3.current
				if current ~= nil then
					current(a, b)
				end
			end
		end
		return functions
	end, {})
	local ref4 = React.useRef(0)
	local ref5 = React.useRef(false)
	local ref6 = React.useRef(0)

	local ref7 = React.useRef(nil)
	local refresh = React.useCallback(function(p)
		if ref5.current or DateTime.now().UnixTimestampMillis < ref4.current then
			return
		end

		local current = ref7.current
		if FFlagMomentsNavigationEvent and p ~= nil and current ~= nil then
			current(p)
		end
		ref5.current = true
		ref6.current += 1
		local refCurrent = ref6.current
		feedStore.refresh()

		task.spawn(function()
			while ref5.current and refCurrent == ref6.current do
				local status = feedStore.getStatus(false)
				if status == "Loaded" or status == "Empty" then
					ref5.current = false
					ref4.current = DateTime.now().UnixTimestampMillis + 1000

					return
				elseif status == "Failed" or FFlagMomentsParentTimeLimit and status == "LimitReached" then
					ref5.current = false
					return
				end
				task.wait()
			end
		end)
	end, { feedStore })

	local prependMoment = React.useCallback(function(moment)
		feedStore.prependItem({ kind = "moment", moment = moment })
		local current = ref.current
		if current ~= nil then
			current.scrollToIndex(1)
		end
	end, { feedStore })

	local ref8 = React.useRef(nil)
	local hasOpenAvatarLookTryOn = useMomentsHost().openAvatarLookTryOn ~= nil

	local recommendationSource = FFlagMomentsPostInsightsIxpEnabled and source.recommendationSource or false

	local onItemBecameActive = React.useCallback(function(data)
		if data.kind ~= "moment" and (not FFlagMomentsRenderAvatarPostsInFeed or data.kind ~= "avatarMoment") then
			return
		end
		local moment = data.moment
		if FFlagMomentsDeferAvatarPostsHydration and data.kind == "avatarMoment" and data.deferred ~= nil then
			local loadResult = data.deferred.getLoadResult(false)
			if loadResult == nil or loadResult.item == nil then
				return
			end
			moment = loadResult.item.moment
		end

		if FFlagMomentsPostInsightsIxpEnabled then
			require(Moments.Analytics.logPostInsightsLayerExposure)(moment, source.recommendationSource)
		end
		local current = ref8.current
		logMomentViewBegan(
			moment,
			momentsSession.getSessionSource(false),
			if FFlagMomentsNavigationEvent and current ~= nil then current() else nil,
			if FFlagMomentsImpressionPrimaryEntity then hasOpenAvatarLookTryOn else nil
		)
	end, { momentsSession, hasOpenAvatarLookTryOn, recommendationSource })

	local includeRecommendationDetail = props.telemetry ~= nil
	local callback = React.useCallback(function(p, data)
		local makeMomentsNavigationFields = require(Moments.Analytics.makeMomentsNavigationFields)
		fireAnalyticsEvent(
			EventNames.MomentsNavigationEvent,
			makeMomentsNavigationFields({
				feedItemId = p.itemId,
				viewId = data.viewId,
				durationSeconds = data.durationSeconds,
				destinationType = data.destination,
				itemPosition = data.itemPosition,
				tracingId = p.tracingId,
				includeRecommendationDetail = includeRecommendationDetail,
				clientEventTimestampMs = DateTime.now().UnixTimestampMillis,
			})
		)
	end, { includeRecommendationDetail })

	local onEndStateReached = React.useCallback(function(itemPosition: number)
		logFeedEndStateReached({
			source = momentsSession.getSessionSource(false),
			recommendationSource = source.recommendationSource or "",
			feedSourceId = source.id or "",
			itemPosition = itemPosition,
		})
	end, { momentsSession, source })

	local feedTelemetry = useFeedTelemetry(feedStore.pager, {
		telemetry = telemetry,
		active = isActiveFeed and not isLimitReached,
		getAttribution = feedItemAttribution,
		recommendationSource = source.recommendationSource,
		onItemBecameActive = onItemBecameActive,
		onEndStateReached = onEndStateReached,
		onViewEnded = if FFlagMomentsNavigationEvent then callback else nil,
		inactiveDestination = if FFlagMomentsNavigationEvent then props.inactiveDestination else nil,
		getIsAway = if FFlagMomentsEndDwellWhenAppHidden
			then require(parent.AppAttention.GetAppAttentionStore)(false).getIsAway
			else nil,

		visible = if FFlagMomentsEndDwellWhenAppHidden then v2 else nil,
	})
	ref8.current = feedTelemetry.getViewId
	ref7.current = feedTelemetry.flushView
	ref3.current = feedTelemetry.noteUserStep

	React.useImperativeHandle(props.controllerRef, function()
		return {
			prependMoment = prependMoment,
			refresh = refresh,
			flushView = feedTelemetry.flushView,
		}
	end, { prependMoment, refresh, feedTelemetry.flushView })

	local ref9 = React.useRef(v2)
	React.useEffect(function()
		local current = ref9.current
		ref9.current = v2
		if v2 and not current then
			local currentItem = feedStore.pager.getCurrentItem(false)
			if currentItem ~= nil then
				onItemBecameActive(currentItem)
			end
		end
	end, { v2, feedStore, onItemBecameActive })

	local callback2 = React.useCallback(function()
		local current = ref.current
		if current ~= nil then
			current.next()
		end
	end, {})
	local onScrollToPrevious = React.useCallback(function()
		local current = ref.current
		if current ~= nil then
			current.previous()
		end
	end, {})

	local signalState5
	local signalState6
	if FFlagMomentsOptimisticProfilePending then
		signalState5 = SignalsReact.useSignalState(feedStore.getInitialIndex)
		signalState6 = SignalsReact.useSignalState(feedStore.getError)
	end

	local v6 = FFlagMomentsFixTappedMomentIndex and signalState5 ~= nil and signalState5 ~= math.huge
	local signalState7 = SignalsReact.useSignalState(feedStore.getLoadMoreFailed)
	local ref10 = React.useRef({})

	React.useEffect(function()
		return function()
			ref6.current += 1
			ref5.current = false
			ref4.current = 0
		end
	end, { feedStore })

	local ref11 = React.useRef(false)
	local ref12 = React.useRef(false)

	React.useEffect(function()
		if not ref11.current then
			ref11.current = true
			if trackSurfaceLoad then
				MomentsSurfaceLoadManager.renderStarted()
				MomentsSurfaceLoadManager.surfaceMounted()
			end
			fireAnalyticsEvent(EventNames.MomentsFirstUIRenderedTimestamp, {
				value = if trackSurfaceLoad and MomentsSurfaceLoadManager.isSessionActive()
					then MomentsSurfaceLoadManager.elapsedMs()
					else DateTime.now().UnixTimestampMillis,
			})
		end
	end, {})

	React.useEffect(function()
		if trackSurfaceLoad then
			return
		end
		if not ref12.current and (signalState4 == "Loaded" or signalState4 == "LoadingMore") then
			ref12.current = true
			fireAnalyticsEvent(EventNames.MomentsFirstContentLoadedTimestamp, {
				value = DateTime.now().UnixTimestampMillis,
			})
		end
	end, { signalState4 })

	local ref13 = React.useRef(nil)

	React.useEffect(function()
		if signalState4 ~= ref13.current then
			if signalState4 == "Failed" then
				fireAnalyticsEvent(EventNames.FeedLoadFailed, {
					recommendationSource = source.recommendationSource or "",
					feedSourceId = source.id or "",
					failureReason = feedStore.getError(false) or "",
				})
			elseif signalState4 == "Empty" then
				fireAnalyticsEvent(EventNames.FeedNoMomentsFetched, {
					recommendationSource = source.recommendationSource or "",
					feedSourceId = source.id or "",
				})
			end
		end
		ref13.current = signalState4
	end, { signalState4 })

	local ref14 = React.useRef(false)

	React.useEffect(function()
		if signalState7 and not ref14.current then
			local items = feedStore.pager.getItems(false)
			local item = items[feedStore.pager.getCurrentIndex(false)]
			local v = if item ~= nil then feedItemAttribution(item) else nil
			fireAnalyticsEvent(EventNames.FeedLoadMoreFailed, {
				recommendationSource = source.recommendationSource or "",
				feedSourceId = source.id or "",
				itemId = if v ~= nil then v.itemId else nil,
				tracingId = if v ~= nil then v.tracingId else nil,
			})
		end
		ref14.current = signalState7
	end, { signalState7 })

	local removeCurrentItem = React.useCallback(function()
		local currentIndex = feedStore.pager.getCurrentIndex(false)
		local current = ref.current
		if current ~= nil then
			current.removeItem(currentIndex)
		end
	end, { feedStore })

	local onConfirm = React.useCallback(
		function()
			if signalState3 then
				local momentId = signalState3.momentId
				local feedItemId = signalState3.feedItemId
				local feedSessionId = signalState3.feedSessionId

				if feedItemId == nil or feedItemId == "" then
					momentsSession.clearPendingDeletion()
					return
				end

				task.spawn(function()
					local result = deleteMoment(feedItemId)
					local success, result2 = result:await()
					if not success then
						getLogger():warning("Failed to delete moment {}: {}", momentId, tostring(result2)) -- inferred equivalent call
					end
				end)
				removeCurrentItem()

				if FFlagMomentsRemoveDeletedFromProfile or FFlagMomentsOptimisticProfilePending then
					GetDeletedMomentsStore(false).markDeleted(momentId)
				end

				local feedActionFields = makeFeedActionFields(momentId, feedItemId, feedSessionId, "delete")
				if feedActionFields then
					fireAnalyticsEvent(EventNames.MomentItemDeleted, feedActionFields)
				end
				toastStore.triggerToast({ title = localization.deletedToast, text = "", variant = "snackbar" })
			end
			momentsSession.clearPendingDeletion()
		end,
		{
			signalState3,
			momentsSession,
			toastStore,
			localization,
			removeCurrentItem,
		}
	)

	local onCancel = React.useCallback(function()
		momentsSession.clearPendingDeletion()
	end, { momentsSession })

	local callback3 = React.useCallback(function(data, failureReason: string?)
		getLogger():debug( -- inferred equivalent call
			"Filtering moment after media load failure | momentId: {}, assetId: {}, captureType: {}, failureReason: {}",
			data.momentId,
			tostring(data.assetId),
			data.metadata.captureType.Name,
			failureReason or "nil"
		)
		local mediaLoadEventFields = makeMediaLoadEventFields(data, source)
		if failureReason ~= nil then
			mediaLoadEventFields.failureReason = failureReason
		end
		fireAnalyticsEvent(EventNames.FeedMediaLoadFailed, mediaLoadEventFields)
	end, { source })

	local callback4 = React.useCallback(function(targetId: string, p: string?)
		if not FFlagMomentsDeferAvatarPostsHydration and ref10.current[targetId] then
			return
		end

		local items = feedStore.pager.getItems(false)

		for k, item in items do
			if
				(item.kind == "moment" or FFlagMomentsRenderAvatarPostsInFeed and item.kind == "avatarMoment")
				and item.moment.momentId == targetId
			then
				if FFlagMomentsDeferAvatarPostsHydration then
					local key
					if item.kind == "avatarMoment" and item.deferred ~= nil then
						key = item
					else
						key = targetId
					end

					if ref10.current[key] then
						return
					end
					ref10.current[key] = true
				else
					ref10.current[targetId] = true
				end
				callback3(item.moment, p)
				if FFlagMomentsFixTappedMomentIndex and feedStore.isInitialMoment(item) then
					local v = {
						kind = "unavailableMoment",
						targetId = targetId,
						isModerated = false,
					}
					local clone = table.clone(items)
					clone[k] = v
					feedStore.pager.setItems(clone)
					return
				end
				local current = ref.current
				if current ~= nil then
					current.removeItem(k)
				else
					feedStore.pager.removeItem(k)
				end
				return
			end
		end
	end, { feedStore, callback3 })

	local onMediaItemLoadAttempted = React.useCallback(function(momentId: string)
		Analytics.reportMomentsFeedMediaLoad("attempted", feedStore.observabilityFeedType)

		if FFlagMomentsFeedMediaLoadAttemptedEvent then
			for _, item in feedStore.pager.getItems(false) do
				if item.kind == "moment" and item.moment.momentId == momentId then
					fireAnalyticsEvent(EventNames.FeedMediaLoadAttempted, makeMediaLoadEventFields(item.moment, source))
					return
				end
			end
		end
	end, { feedStore, source })

	local onMediaItemFailed = React.useCallback(function(p: string, p2: string?)
		Analytics.reportMomentsFeedMediaLoad("failed", feedStore.observabilityFeedType, p2)
		callback4(p, p2)
	end, { feedStore, callback4 })

	if FFlagMomentsDeferAvatarPostsHydration then
		React.useEffect(function()
			local set = {}
			local flag = false
			local effect = Signals.createEffect(function(p)
				local items = feedStore.pager.getItems(p)
				for _, item in items do
					if item.kind == "avatarMoment" and item.deferred ~= nil then
						local loadResult = item.deferred.getLoadResult(p)
						local momentId = item.moment.momentId
						if loadResult ~= nil and loadResult.item == nil and not set[item] then
							set[item] = true
							task.defer(function()
								if not flag then
									onMediaItemFailed(momentId, "avatar post hydration failed")
								end
							end)
						end
					end
				end
				local reconcileStatusAfterRemoval = feedStore.reconcileStatusAfterRemoval
				if #items == 0 and reconcileStatusAfterRemoval ~= nil then
					reconcileStatusAfterRemoval()
				end
			end)
			return function()
				flag = true
				effect()
			end
		end, { feedStore, onMediaItemFailed })
	end

	local value = React.useMemo(
		function()
			return {
				getStatus = feedStore.getStatus,
				isActiveFeed = isActiveFeed,
				isPlaybackActive = v2,
				getCurrentIndex = if FFlagMomentsRenderAvatarPostsInFeed then feedStore.pager.getCurrentIndex else nil,
				getCurrentItem = if FFlagMomentsCommentDeepLinks then feedStore.pager.getCurrentItem else nil,
				recommendationSource = source.recommendationSource,
				logAction = function(p, p2, p3)
					return telemetry.logAction(p, p2, p3)
				end,
				logPreference = if FFlagMomentsCreatorFollowPreference
					then function(a, b)
						local logPreference = telemetry.logPreference
						assert(
							logPreference ~= nil,
							"Expected preference telemetry when follow preferences are enabled"
						)

						logPreference(a, b)
					end
					else nil,

				logCommentImpression = if FFlagMomentsCommentLevelEvents then telemetry.logCommentImpression else nil,
				logCommentAction = if FFlagMomentsCommentLevelEvents then telemetry.logCommentAction else nil,
				flushView = feedTelemetry.flushView,

				getChromeVisible = immersiveChromeStore.getChromeVisible,
				revealChrome = immersiveChromeStore.revealChrome,
				removeCurrentItem = removeCurrentItem,
				setNotInterestedSheetOpen =
					if FFlagMomentsNotInterested and v4 and telemetry ~= noopTelemetry then v4 else nil,

				scrollToNext = callback2,
				loadMoreBeyondLimit = feedStore.loadBeyondLimit,
				getCanLoadMoreBeyondLimit = feedStore.getCanLoadMoreBeyondLimit,
				caughtUpState = props.caughtUpState,
			}
		end,
		{
			feedStore,
			isActiveFeed,
			v2,
			source,
			telemetry,
			feedTelemetry.flushView,
			immersiveChromeStore,
			removeCurrentItem,
			callback2,
			v4,
			props.caughtUpState,
		}
	)

	local active2 = active and signalState4 ~= "Failed" and signalState4 ~= "Empty" and not isLimitReached

	local hasAppNavBarHideAfterSwipes = FFlagMomentsHideNavBarOnScroll and props.appNavBarHideAfterSwipes ~= nil
	local element = React.createElement(ImmersiveChromeController, {
		pager = feedStore.pager,
		active = isActiveFeed and v2,
		controllerRef = ref,
		coveringOverlay = coveringOverlay,
		hideAppNavBarAfterSwipes = if hasAppNavBarHideAfterSwipes then props.appNavBarHideAfterSwipes else nil,
	})

	local feed = React.createElement(feedContext.Provider, { value = value }, {
		Root = React.createElement("Frame", {
			AnchorPoint = props.AnchorPoint,
			BackgroundTransparency = 1,
			LayoutOrder = props.LayoutOrder,
			Position = props.Position,
			Size = props.Size or UDim2.fromScale(1, 1),
			ZIndex = props.ZIndex,
		}, {
			Pager = withLimitReachedHidden(
				isLimitReached,
				React.createElement(verticalPager, {
					store = feedStore.pager,
					renderItem = renderFeedItem,
					keyExtractor = feedItemKey,
					analytics = analytics,
					onEndReached = feedStore.loadMore,
					active = active2,
					controllerRef = ref,
					initialIndex = if FFlagMomentsOptimisticProfilePending
						then (if v6 then nil else signalState5 or props.initialIndex)
						else props.initialIndex,
					tuning = props.pager,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 1,
				})
			),

			StateOverlay = React.createElement(FeedStateView, {
				status = signalState4,
				loadMoreFailed = signalState7 or FFlagMomentsOptimisticProfilePending and signalState6 ~= nil,
				onRetry = feedStore.retry,
				emptyContent = props.emptyContent,
				emptyState = props.emptyState,
				zIndex = 2,
				active = if FFlagMomentsContextualMenuFocusNavigation then active else nil,
			}),

			NavBar = if v3 and (signalState4 == "Loaded" or signalState4 == "LoadingMore")
				then React.createElement(FeedNavigationBar, {
					pager = feedStore.pager,
					active = active,
					onScrollToNext = callback2,
					onScrollToPrevious = onScrollToPrevious,
					zIndex = 3,
				})
				else nil,

			ImmersiveController = if hasAppNavBarHideAfterSwipes then nil else element,

			ImmersiveControllerAppNavBar = if hasAppNavBarHideAfterSwipes then element else nil,

			SwipeLatency = React.createElement(SwipeLatencyTracker, {
				pager = feedStore.pager,
				controllerRef = ref,
				onTargetCommittedRef = ref2,
			}),

			DeletionDialog = if signalState3 ~= nil and (not FFlagMomentsSearchInterface or isActiveFeed)
				then React.createElement(DeletionConfirmationDialog, {
					onCancel = onCancel,
					onConfirm = onConfirm,
				})
				else nil,
		}),
	})

	return React.createElement(
		MomentMediaCoordinatorProvider,
		{
			pager = feedStore.pager,
			playbackActive = playbackActive,
			createCoordinator = props.createCoordinator,
			onMediaItemLoadAttempted = onMediaItemLoadAttempted,
			onMediaItemFailed = onMediaItemFailed,
		},
		if trackSurfaceLoad then {
			Feed = feed,
			SurfaceReadyTracker = React.createElement(SurfaceReadyTracker, { pager = feedStore.pager }),
		} else feed
	)
end

return Feed