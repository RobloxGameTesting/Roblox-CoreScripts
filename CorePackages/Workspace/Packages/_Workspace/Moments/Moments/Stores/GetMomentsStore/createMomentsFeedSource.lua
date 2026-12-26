local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)
local Promise = require(parent.Promise)
local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)
local SharedFlags = require(parent.SharedFlags)

local Feed = require(Moments.Components.Feed)
local Analytics = MomentsCommon.Analytics
local RecommendationSource = MomentsCommon.Analytics.RecommendationSource

local SignalTracker = require(Moments.SignalTracker)
local MomentsGetMomentsTrendingStore = require(parent.DataHydration.MomentsGetMomentsTrendingStore)
local MomentsGetPostAssetStore = require(parent.DataHydration.MomentsGetPostAssetStore)
local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)
local createPendingFeedGetter = require(script.Parent.createPendingFeedGetter)
local MomentsGetMomentsUserStore = require(parent.DataHydration.MomentsGetMomentsUserStore)
local getLocalUserId = require(Moments.Utils.getLocalUserId)
local fetchMomentsByIds = require(script.Parent.fetchMomentsByIds)
local deferAvatarMomentFeedItems = require(script.Parent.deferAvatarMomentFeedItems)
local hydrateAvatarMomentFeedItems = require(script.Parent.hydrateAvatarMomentFeedItems)
local shouldShowMomentInFeed = require(script.Parent.shouldShowMomentInFeed)
local reportUnavailableFeedItem = require(script.Parent.reportUnavailableFeedItem)
local GetDeepLinkStore = require(Moments.Stores.GetDeepLinkStore)
local createDeepLinkStore = require(Moments.Stores.GetDeepLinkStore.createDeepLinkStore)
local GetReactionsStore = require(Moments.Stores.GetReactionsStore)
local GetShareCountsStore = require(Moments.Stores.GetShareCountsStore)
local FFlagMomentsOptimisticProfilePending = SharedFlags.FFlagMomentsOptimisticProfilePending
local FFlagMomentsModeratedMomentPage = require(Moments.Flags.FFlagMomentsModeratedMomentPage)
local FFlagMomentsComments = SharedFlags.FFlagMomentsComments
local FFlagMomentsRenderAvatarPostsInFeed = SharedFlags.FFlagMomentsRenderAvatarPostsInFeed
local FFlagMomentsDeferAvatarPostsHydration = SharedFlags.FFlagMomentsDeferAvatarPostsHydration
local FFlagMomentsCommentDeepLinks = SharedFlags.FFlagMomentsCommentDeepLinks

local MomentsGetMomentsCommentsStore =
	if FFlagMomentsComments then require(parent.DataHydration.MomentsGetMomentsCommentsStore) else nil

local MomentStatus = MomentsTypes.Enums.MomentStatus

local function withCommentsSeeding(onAccepted, commentsStore, ownerGeneration: number?, mergedComments) -- 1 equivalent call inferred from this helper
	if commentsStore == nil or ownerGeneration == nil or mergedComments == nil then
		return onAccepted
	end

	return function()
		if onAccepted ~= nil then
			onAccepted()
		end
		commentsStore.upsertMomentComments(mergedComments, ownerGeneration)
	end
end

local function defaultFetchDeepLinkedMoments(p: string, p2: string?)
	return Promise.resolve():andThen(function()
		return fetchMomentsByIds({ p }, p2)
	end)
end

local function mergeCommentsByFeedItemId(mergedComments, commentsByFeedItemId) -- 2 equivalent calls inferred from this helper
	if commentsByFeedItemId == nil then
		return mergedComments
	end
	local mergedComments2 = mergedComments or {}
	for k, comment in commentsByFeedItemId do
		mergedComments2[k] = comment
	end
	return mergedComments2
end

local function hasDeepLinkIdentity(p, id: string): boolean -- 3 equivalent calls inferred from this helper
	if p.momentId == id then
		return true
	end
	local recommendationMetadata = p.recommendationMetadata
	return recommendationMetadata ~= nil and recommendationMetadata.feedItemId == id
end

local function findDeepLinkTarget(moments, targetId: string) -- 2 equivalent calls inferred from this helper
	for _, moment in moments do
		if hasDeepLinkIdentity(moment, targetId) then -- inferred equivalent call
			return moment
		end
	end
	return nil
end

local function makeUnavailableMomentItem(targetId: string, moments, moments2)
	local deepLinkTarget = findDeepLinkTarget(moments, targetId) or findDeepLinkTarget(moments2, targetId) -- inferred equivalent call
	local isModerated = deepLinkTarget ~= nil
		and deepLinkTarget.status ~= MomentStatus.Deleted
		and deepLinkTarget.isModerated == true
	return { kind = "unavailableMoment", targetId = targetId, isModerated = isModerated }
end

local function loadDeepLinkedMomentsForUnavailableDialog(
	fetchDeepLinkedMoments,
	deepLinkedMomentId: string,
	deepLinkedMomentTargetIdType: string?,
	deepLinkFetchTimeoutSeconds: number
)
	local deepLinkedMoments = fetchDeepLinkedMoments(deepLinkedMomentId, deepLinkedMomentTargetIdType)
	local result = deepLinkedMoments:catch(function()
		return nil
	end)
	local promise = Promise.delay(deepLinkFetchTimeoutSeconds):andThen(function()
		return nil
	end)

	local success, result2 = Promise.race({ result, promise }):await()
	if success and type(result2) == "table" then
		return result2
	end
	return nil
end

local function createMomentsFeedSource(callback, options)
	local options2 = options or {}
	local trendingStore =
		if options2.trendingStore ~= nil then options2.trendingStore else MomentsGetMomentsTrendingStore(false)
	local commentsStore
	if FFlagMomentsComments then
		commentsStore = options2.commentsStore
		if commentsStore == nil and MomentsGetMomentsCommentsStore ~= nil then
			commentsStore = MomentsGetMomentsCommentsStore(false)
		end
	end
	local deepLinkStore = options2.deepLinkStore or GetDeepLinkStore()
	local fetchDeepLinkedMoments = options2.fetchDeepLinkedMoments or defaultFetchDeepLinkedMoments
	local deepLinkFetchTimeoutSeconds = options2.deepLinkFetchTimeoutSeconds or 20

	local nextCursor
	local pendingFeedGetter
	if FFlagMomentsOptimisticProfilePending then
		local localUserId = options2.localUserId or getLocalUserId()
		if localUserId ~= nil then
			pendingFeedGetter = createPendingFeedGetter(
				localUserId,
				options2.userStore or MomentsGetMomentsUserStore(false)
			)
		end
	end

	return {
		id = "trending",
		getPendingItems = pendingFeedGetter,
		recommendationSource = RecommendationSource.Trending,

		fetchAsync = function(p)
			local ownerGeneration
			if commentsStore ~= nil then
				ownerGeneration = commentsStore.getOwnerGeneration(false)
			end

			local v = p or nextCursor
			local signalTracker = options2.signalTracker
			local signalsPayload = if signalTracker then signalTracker:getSignalsPayload() else nil
			local success, message = trendingStore.getTrending(callback(false), v, signalsPayload):await()
			if not success then
				error(message)
			end

			local mergedComments = mergeCommentsByFeedItemId(nil, message.commentsByFeedItemId) -- inferred equivalent call

			nextCursor = message.nextCursor or nextCursor

			if p == nil then
				GetReactionsStore(false).clear()
				GetShareCountsStore(false).clear()
			end

			GetReactionsStore(false).setBatchReactionCounts(message.reactionsByMomentId or {})
			GetShareCountsStore(false).setBatchShareCounts(message.shareInfoByMomentId or {})

			local items = {}
			local onAccepted
			local momentId
			local id

			if p == nil then
				local deepLinkedMomentId = deepLinkStore.getDeepLinkedMomentId(false)
				local deepLinkedMomentTargetIdType = deepLinkStore.getDeepLinkedMomentTargetIdType(false)
				if deepLinkedMomentId ~= nil then
					local momentIdSet = {}
					local moment
					for _, moment2 in message.moments do
						momentIdSet[moment2.momentId] = true
						if moment == nil and hasDeepLinkIdentity(moment2, deepLinkedMomentId) then -- inferred equivalent call
							moment = moment2
						end
					end

					local flag = false
					local flag2 = false

					local feedItemId
					if moment ~= nil and shouldShowMomentInFeed(moment) then
						table.insert(items, { kind = "moment", moment = moment })
						momentId = moment.momentId
						flag = true
						if FFlagMomentsCommentDeepLinks then
							feedItemId = moment.recommendationMetadata.feedItemId
						end
					else
						local deepLinkedMomentsForUnavailableDialog = loadDeepLinkedMomentsForUnavailableDialog(
							fetchDeepLinkedMoments,
							deepLinkedMomentId,
							deepLinkedMomentTargetIdType,
							deepLinkFetchTimeoutSeconds
						)

						if deepLinkedMomentsForUnavailableDialog ~= nil then
							mergedComments = mergeCommentsByFeedItemId( -- inferred equivalent call
								mergedComments,
								deepLinkedMomentsForUnavailableDialog.commentsByFeedItemId
							)
							if deepLinkedMomentsForUnavailableDialog.reactionsByMomentId then
								GetReactionsStore(false).setBatchReactionCounts(deepLinkedMomentsForUnavailableDialog.reactionsByMomentId)
							end
							if deepLinkedMomentsForUnavailableDialog.shareInfoByMomentId then
								GetShareCountsStore(false).setBatchShareCounts(deepLinkedMomentsForUnavailableDialog.shareInfoByMomentId)
							end

							for _, moment2 in deepLinkedMomentsForUnavailableDialog.moments do
								local deepLinkIdentity = hasDeepLinkIdentity(moment2, deepLinkedMomentId) -- inferred equivalent call
								local result = shouldShowMomentInFeed(moment2)
								if not result or not deepLinkIdentity then
									continue
								end
								table.insert(items, { kind = "moment", moment = moment2 })
								flag = true
								if FFlagMomentsCommentDeepLinks then
									feedItemId = moment2.recommendationMetadata.feedItemId
								end
							end

							flag2 = not flag
							if FFlagMomentsModeratedMomentPage and flag2 then
								table.insert(
									items,
									makeUnavailableMomentItem(
										deepLinkedMomentId,
										deepLinkedMomentsForUnavailableDialog.moments,
										message.moments
									)
								)
							end
						end
					end

					if flag or flag2 then
						local v2 = flag2 and not FFlagMomentsModeratedMomentPage
						local feedItemId2 = feedItemId
						onAccepted = function()
							if deepLinkStore.getDeepLinkedMomentId(false) == deepLinkedMomentId then
								deepLinkStore.setDeepLinkedMomentId(nil)
								if FFlagMomentsCommentDeepLinks then
									deepLinkStore.resolvePendingCommentsTarget(deepLinkedMomentId, feedItemId2)
								end
								if v2 and options2.onDeepLinkedMomentUnavailable ~= nil then
									options2.onDeepLinkedMomentUnavailable()
								end
							end
						end
					end
				end
			end

			if FFlagMomentsComments then
				onAccepted = withCommentsSeeding(onAccepted, commentsStore, ownerGeneration, mergedComments) -- inferred equivalent call
			end

			local item = items[1]
			if FFlagMomentsOptimisticProfilePending and p == nil and item ~= nil then
				if item.kind == "moment" then
					id = item.moment.momentId
				elseif item.kind == "unavailableMoment" then
					id = item.targetId
				end
			end

			for _, moment in message.moments do
				Analytics.reportMomentsFeedItemsReceived(RecommendationSource.Trending)
				if momentId == nil or moment.momentId ~= momentId then
					local result = shouldShowMomentInFeed(moment)
					if result then
						table.insert(items, { kind = "moment", moment = moment })
					else
						reportUnavailableFeedItem(moment, RecommendationSource.Trending)
					end
				end
			end

			if FFlagMomentsRenderAvatarPostsInFeed then
				if FFlagMomentsDeferAvatarPostsHydration then
					deferAvatarMomentFeedItems(items, options2.postAssetStore or MomentsGetPostAssetStore(false))
				else
					items = hydrateAvatarMomentFeedItems(
						items,
						options2.postAssetStore or MomentsGetPostAssetStore(false)
					)
				end
			end

			return {
				items = items,
				initialMomentId = id,
				nextCursor = message.nextCursor,
				onAccepted = onAccepted,
			}
		end,
	}
end

return createMomentsFeedSource