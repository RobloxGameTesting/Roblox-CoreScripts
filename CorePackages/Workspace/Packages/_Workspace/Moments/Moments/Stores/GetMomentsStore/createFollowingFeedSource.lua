local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)
local SharedFlags = require(parent.SharedFlags)

local Feed = require(Moments.Components.Feed)
local Analytics = MomentsCommon.Analytics
local RecommendationSource = MomentsCommon.Analytics.RecommendationSource

local MomentsGetMomentsFollowingStore = require(parent.DataHydration.MomentsGetMomentsFollowingStore)
local MomentsGetPostAssetStore = require(parent.DataHydration.MomentsGetPostAssetStore)
local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)
local deferAvatarMomentFeedItems = require(script.Parent.deferAvatarMomentFeedItems)
local hydrateAvatarMomentFeedItems = require(script.Parent.hydrateAvatarMomentFeedItems)
local shouldShowMomentInFeed = require(script.Parent.shouldShowMomentInFeed)
local reportUnavailableFeedItem = require(script.Parent.reportUnavailableFeedItem)
local GetReactionsStore = require(Moments.Stores.GetReactionsStore)
local GetShareCountsStore = require(Moments.Stores.GetShareCountsStore)
local FFlagMomentsComments = SharedFlags.FFlagMomentsComments
local FFlagMomentsRenderAvatarPostsInFeed = SharedFlags.FFlagMomentsRenderAvatarPostsInFeed
local FFlagMomentsDeferAvatarPostsHydration = SharedFlags.FFlagMomentsDeferAvatarPostsHydration

local MomentsGetMomentsCommentsStore =
	if FFlagMomentsComments then require(parent.DataHydration.MomentsGetMomentsCommentsStore) else nil

local function createFollowingFeedSource(options)
	local options2 = options or {}
	local followingStore =
		if options2.followingStore ~= nil then options2.followingStore else MomentsGetMomentsFollowingStore(false)
	local commentsStore
	if FFlagMomentsComments then
		commentsStore = options2.commentsStore
		if commentsStore == nil and MomentsGetMomentsCommentsStore ~= nil then
			commentsStore = MomentsGetMomentsCommentsStore(false)
		end
	end

	return {
		id = "following",
		recommendationSource = RecommendationSource.Following,
		endsWithCaughtUp = true,

		fetchAsync = function(p)
			local ownerGeneration = if commentsStore ~= nil then commentsStore.getOwnerGeneration(false) else nil

			local success, message = followingStore.getFollowing(p):await()
			if not success then
				error(message)
			end

			GetReactionsStore(false).setBatchReactionCounts(message.reactionsByMomentId or {})
			GetShareCountsStore(false).setBatchShareCounts(message.shareInfoByMomentId or {})

			local items = {}
			for _, moment in message.moments do
				Analytics.reportMomentsFeedItemsReceived(RecommendationSource.Following)
				if shouldShowMomentInFeed(moment) then
					table.insert(items, { kind = "moment", moment = moment })
				else
					reportUnavailableFeedItem(moment, RecommendationSource.Following)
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

			local onAccepted
			local commentsByFeedItemId = message.commentsByFeedItemId

			if
				FFlagMomentsComments
				and commentsStore ~= nil
				and ownerGeneration ~= nil
				and commentsByFeedItemId ~= nil
			then
				local currentCommentsStore = commentsStore

				onAccepted = function()
					currentCommentsStore.upsertMomentComments(commentsByFeedItemId, ownerGeneration)
				end
			end

			return {
				items = items,
				nextCursor = message.nextCursor,
				onAccepted = onAccepted,
			}
		end,
	}
end

return createFollowingFeedSource