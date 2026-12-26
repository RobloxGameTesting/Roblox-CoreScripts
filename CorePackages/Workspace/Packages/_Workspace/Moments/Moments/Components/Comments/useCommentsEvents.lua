local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local MomentsTypes = require(parent.MomentsTypes)
local MomentsCommon = require(parent.MomentsCommon)
local MomentsGetMomentsCommentsStore = require(parent.DataHydration.MomentsGetMomentsCommentsStore)
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local AppAppLifecycleObserverService = require(parent.RoactServiceTags).AppAppLifecycleObserverService

local useFeedOptional = require(Moments.Components.Feed.FeedContext).useFeedOptional
local FeedTypes = require(Moments.Components.Feed.FeedTypes)
local makeRecommendationAttribution = require(Moments.Analytics.makeRecommendationAttribution)
local makeCommentCountFields = require(Moments.Analytics.makeCommentCountFields)
local RecommendationContentType = require(Moments.Analytics.RecommendationContentType)
local FFlagMomentsCommentsCountAnalytics = require(Moments.Flags.FFlagMomentsCommentsCountAnalytics)
local FFlagMomentsEndDwellWhenAppHidden = require(Moments.Flags.FFlagMomentsEndDwellWhenAppHidden)
local FFlagMomentsCommentLevelEvents = require(Moments.Flags.FFlagMomentsCommentLevelEvents)
local getCommentsSheetStore = require(script.Parent.Sheet.getCommentsSheetStore)
local createCommentsRecommendationSession = require(script.Parent.createCommentsRecommendationSession)
local createCommentsAnalyticsSession = require(script.Parent.createCommentsAnalyticsSession)
local useCommentCapabilities = require(script.Parent.useCommentCapabilities)
local createCommentsSheetStore = require(script.Parent.Sheet.createCommentsSheetStore)
local FFlagMomentsCommentDeepLinks = require(parent.SharedFlags).FFlagMomentsCommentDeepLinks
local GetDeepLinkStore = if FFlagMomentsCommentDeepLinks then require(Moments.Stores.GetDeepLinkStore) else nil

local emitFeedCommentImpression =
	if FFlagMomentsCommentLevelEvents then require(Moments.Analytics.emitFeedCommentImpression) else nil

local emitFeedCommentAction =
	if FFlagMomentsCommentLevelEvents then require(Moments.Analytics.emitFeedCommentAction) else nil

local function logCommentImpressionWithoutFeedType(p)
	emitFeedCommentImpression(p, nil)
end

local function logCommentActionWithoutFeedType(p)
	emitFeedCommentAction(p, nil)
end

local function useCommentsEvents(p, callback, p2)
	local feedOptional = useFeedOptional()
	local roactService = useRoactService(AppAppLifecycleObserverService)
	local commentsSheetStore = getCommentsSheetStore(false)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local isPlaybackActive = feedOptional ~= nil and feedOptional.isActiveFeed and feedOptional.isPlaybackActive
	local result = React.useMemo(function()
		local signal, set = Signals.createSignal(true)
		return { get = signal, set = set }
	end, {})

	React.useEffect(function()
		if roactService == nil then
			return
		end

		local onHideConnection = roactService.OnHide:Connect(function()
			result.set(false)
		end)
		local onUnhideConnection = roactService.OnUnhide:Connect(function()
			result.set(true)
		end)
		return function()
			onHideConnection:Disconnect()
			onUnhideConnection:Disconnect()
		end
	end, { roactService, result })

	local getIsAway = if FFlagMomentsEndDwellWhenAppHidden
		then require(parent.AppAttention.GetAppAttentionStore)(false).getIsAway
		else nil

	React.useEffect(function()
		return Signals.createEffect(function(p)
			local result2 = result.get(p)
			if FFlagMomentsEndDwellWhenAppHidden and getIsAway(p) then
				result2 = false
			end
			local isOpen = commentsSheetStore.getIsOpen(p)
			local openSessionId = commentsSheetStore.getOpenSessionId(p)
			local feedItemId = commentsSheetStore.getFeedItemId(false) or ""
			local current = ref.current
			local refCurrent = ref2.current
			local v = isPlaybackActive and result2 and isOpen

			if current ~= nil then
				if v and commentsSheetStore.getRecommendationSession(feedItemId, openSessionId) == current then
					current.startView()
				else
					current.finishView()
				end
			end
			if refCurrent ~= nil then
				if v and commentsSheetStore.getAnalyticsSession(feedItemId, openSessionId) == refCurrent then
					refCurrent.startView()
				elseif not result2 then
					refCurrent.finishView("app_hidden")
				elseif not isPlaybackActive then
					refCurrent.finishView("navigation_hidden")
				end
			end
		end)
	end, { isPlaybackActive, commentsSheetStore, result })

	React.useEffect(function()
		return function()
			if ref.current ~= nil then
				ref.current.finishView()
			end
			if ref2.current ~= nil then
				ref2.current.finishView("unmounted")
			end
		end
	end, {})

	local canRead = useCommentCapabilities().canRead

	local callback2 = React.useCallback(
		function(p3)
			local feedItemId = if p ~= nil then p.feedItemId else nil
			if feedItemId == nil or feedItemId == "" or not canRead then
				return
			end
			local commentsRecommendationSession
			local recommendationAttribution = makeRecommendationAttribution(p, nil, p2)
			local isProfile = feedOptional ~= nil
				and (
					feedOptional.recommendationSource == MomentsCommon.Analytics.RecommendationSource.Profile
					or feedOptional.recommendationSource == MomentsCommon.Analytics.RecommendationSource.MyMoments
				)

			if feedOptional ~= nil and recommendationAttribution ~= nil then
				local v
				if FFlagMomentsCommentLevelEvents then
					v = {
						sourceSurface = isProfile and "profile" or "watch_tab",
						logImpression = feedOptional.logCommentImpression or logCommentImpressionWithoutFeedType,
						logAction = feedOptional.logCommentAction or logCommentActionWithoutFeedType,
					}
				end
				commentsRecommendationSession = createCommentsRecommendationSession(
					feedOptional.logAction,
					recommendationAttribution,
					callback(false),
					nil,
					v
				)
			end
			local momentsGetMomentsCommentsStore = MomentsGetMomentsCommentsStore(false)
			local ownerGeneration = momentsGetMomentsCommentsStore.getOwnerGeneration(false)
			local fn
			if FFlagMomentsCommentsCountAnalytics then
				fn = function()
					return makeCommentCountFields(momentsGetMomentsCommentsStore.getCachedMomentComments(feedItemId).data(false))
				end
			end
			local commentsAnalyticsSession = createCommentsAnalyticsSession(
				feedItemId,
				isProfile and "profile" or "watch_tab",
				function()
					return momentsGetMomentsCommentsStore.getOwnerGeneration(false) == ownerGeneration
				end,
				nil,
				nil,
				nil,
				fn
			)
			ref.current = commentsRecommendationSession
			ref2.current = commentsAnalyticsSession
			commentsSheetStore.open(
				feedItemId,
				commentsRecommendationSession,
				commentsAnalyticsSession,
				if FFlagMomentsCommentDeepLinks then p3 else nil
			)
		end,
		{
			p or false,
			feedOptional or false,
			commentsSheetStore,
			callback,
			p2 or false,
			canRead,
		}
	)

	if FFlagMomentsCommentDeepLinks and GetDeepLinkStore ~= nil then
		local feedItemId = if p ~= nil then p.feedItemId else nil
		local getCurrentItem = if feedOptional ~= nil then feedOptional.getCurrentItem else nil

		React.useEffect(
			function()
				if
					not isPlaybackActive
					or not canRead
					or getCurrentItem == nil
					or feedItemId == nil
					or feedItemId == ""
				then
					return
				end
				local deepLinkStore = GetDeepLinkStore()
				return Signals.createEffect(function(p)
					local pendingCommentsTarget = deepLinkStore.getPendingCommentsTarget(p)
					if pendingCommentsTarget == nil or pendingCommentsTarget.feedItemId ~= feedItemId then
						return
					end

					local currentItem = getCurrentItem(p)
					local feedItemId2
					if
						currentItem ~= nil and currentItem.kind == "moment"
						or currentItem ~= nil and currentItem.kind == "avatarMoment"
					then
						feedItemId2 = currentItem.moment.recommendationMetadata.feedItemId
					end

					if feedItemId2 ~= feedItemId then
						return
					end
					local result = deepLinkStore.takeCommentsTarget(feedItemId)
					if result ~= nil then
						callback2(result)
					end
				end)
			end,
			{ isPlaybackActive, canRead, getCurrentItem or false, feedItemId or false, callback2 }
		)

		return React.useCallback(function()
			callback2(nil)
		end, { callback2 })
	end

	return callback2
end

return useCommentsEvents