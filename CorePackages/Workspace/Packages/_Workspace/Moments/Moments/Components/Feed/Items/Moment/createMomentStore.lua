local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsCommon = require(parent.MomentsCommon)
local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)
local MomentsTypes = require(parent.MomentsTypes)
local SharedFlags = require(parent.SharedFlags)
local FFlagMomentsOptimisticProfilePending = SharedFlags.FFlagMomentsOptimisticProfilePending
local FFlagMomentsRenderAvatarPostsInFeed = SharedFlags.FFlagMomentsRenderAvatarPostsInFeed
local FFlagMomentsCommentsListCountRefresh = SharedFlags.FFlagMomentsCommentsListCountRefresh
local Signals = require(parent.Signals)

local GetReactionsStore = require(Moments.Stores.GetReactionsStore)
local GetShareCountsStore = require(Moments.Stores.GetShareCountsStore)
local RecommendationContentType = require(Moments.Analytics.RecommendationContentType)
local createReactionsStore = require(Moments.Stores.GetReactionsStore.createReactionsStore)
local createShareCountsStore = require(Moments.Stores.GetShareCountsStore.createShareCountsStore)
local ReactionAction = require(Moments.Enums.ReactionAction)
local FFlagMomentsReactToFeedItemV2 = require(Moments.Flags.FFlagMomentsReactToFeedItemV2)
local FFlagMomentsHideZeroCommentCount = require(Moments.Flags.FFlagMomentsHideZeroCommentCount)

local MomentsGetMomentsCommentsStore =
	if SharedFlags.FFlagMomentsComments then require(parent.DataHydration.MomentsGetMomentsCommentsStore) else nil

local createSignal = Signals.createSignal

local signal = if FFlagMomentsCommentsListCountRefresh then createSignal(nil) else nil

local createComputed = Signals.createComputed

local function createMomentStore(data, options)
	local signal2 = createSignal(data)
	local momentId = data.momentId

	local options2 = options or {}
	local reactionsStore = if options2.reactionsStore ~= nil then options2.reactionsStore else GetReactionsStore(false)
	local shareCountsStore =
		if options2.shareCountsStore ~= nil then options2.shareCountsStore else GetShareCountsStore(false)

	local isExperience = data.kind == "experience" or FFlagMomentsRenderAvatarPostsInFeed and data.kind == "avatar"
	local commentCount
	if data.kind == "experience" then
		commentCount = data.commentCount
	elseif FFlagMomentsRenderAvatarPostsInFeed and data.kind == "avatar" then
		commentCount = data.commentCount
	end

	local getCommentCount, setCommentCount = createSignal(commentCount)
	local getCommentCountIsCapped
	local commentsStore
	if options2.commentsStore ~= nil then
		commentsStore = options2.commentsStore
	elseif MomentsGetMomentsCommentsStore ~= nil then
		commentsStore = MomentsGetMomentsCommentsStore(false)
	end

	local feedItemId = data.feedItemId
	if commentsStore ~= nil and isExperience and feedItemId ~= nil and feedItemId ~= "" then
		local getCommentCount2 = getCommentCount
		local data2 = commentsStore.getCachedMomentComments(feedItemId).data
		getCommentCount = createComputed(function(p)
			local data = data2(p)
			if data ~= nil and data.count ~= nil then
				return data.count
			end
			return getCommentCount2(p)
		end)
		if FFlagMomentsCommentsListCountRefresh then
			getCommentCountIsCapped = createComputed(function(p): boolean?
				local data = data2(p)
				if data ~= nil and data.count ~= nil then
					return data.countIsCapped == true
				end
				return nil
			end)
		end
	end

	if FFlagMomentsCommentsListCountRefresh and getCommentCountIsCapped == nil then
		getCommentCountIsCapped = signal
	end
	if FFlagMomentsHideZeroCommentCount then
		local getCommentCount2 = getCommentCount
		getCommentCount = createComputed(function(p)
			local commentCount = getCommentCount2(p)
			return if commentCount ~= nil and commentCount > 0 then commentCount else nil
		end)
	end
	local signal3, setIsModerated = createSignal(data.isModerated == true)

	local userReaction = reactionsStore.getUserReactionForMoment(momentId)
	local computed = createComputed(function(p)
		return userReaction(p) ~= nil
	end)
	local totalReactionCount = reactionsStore.getTotalReactionCountForMoment(momentId)
	local computed2 = createComputed(function(p)
		local result = totalReactionCount(p)
		return if result > 0 then result else nil
	end)

	local individualReactionCounts = reactionsStore.getIndividualReactionCountsForMoment(momentId)

	local shareInfo = shareCountsStore.getShareInfo(momentId)
	local computed3 = createComputed(function(p)
		local shareCount = shareInfo(p).shareCount
		return if shareCount > 0 then shareCount else nil
	end)
	local function setShareCount(value: number?)
		local result = shareInfo(false)
		shareCountsStore.setShareCount(momentId, value or 0, result.hasShared)
	end

	local function commitReaction(reactionType)
		if FFlagMomentsOptimisticProfilePending and data.isPending then
			return
		end

		local reactToFeedItem = reactionsStore.reactToFeedItem({
			feedItemId = data.feedItemId or momentId,
			entityType = "userCreatedMoment",
			entityId = momentId,
			reactionType = reactionType,
			feedSessionId = data.feedSessionId,
		})

		if type(reactToFeedItem) == "table" and reactToFeedItem.catch ~= nil then
			reactToFeedItem:catch(function() end)
		end
	end
	local function clearReaction()
		if FFlagMomentsOptimisticProfilePending and data.isPending then
			return
		end
		if FFlagMomentsReactToFeedItemV2 then
			local reactionType = userReaction(false)
			if reactionType ~= nil then
				local result = reactionsStore.removeFeedItemReaction({
					feedItemId = data.feedItemId or momentId,
					entityType = "userCreatedMoment",
					entityId = momentId,
					reactionType = reactionType,
					feedSessionId = data.feedSessionId,
				})
				if type(result) == "table" and result.catch ~= nil then
					result:catch(function() end)
				end
				return
			end
		end
		reactionsStore.updateReaction({
			action = ReactionAction.Unreact,
			momentId = momentId,
		})
	end

	local signal4, setScrubPosition = createSignal(nil)
	local computed4 = createComputed(function(p)
		return signal4(p) ~= nil
	end)

	local signal5, setReactionPickerOpen = createSignal(false)

	return {
		getData = signal2,
		getReactionCount = computed2,
		getIndividualReactionCounts = individualReactionCounts,
		getCommentCount = getCommentCount,
		getCommentCountIsCapped = getCommentCountIsCapped,
		setCommentCount = setCommentCount,
		getShareCount = computed3,
		setShareCount = setShareCount,
		getSelectedReaction = userReaction,
		getIsReacted = computed,
		commitReaction = commitReaction,
		clearReaction = clearReaction,
		getIsModerated = signal3,
		setIsModerated = setIsModerated,
		getIsScrubbing = computed4,
		getScrubPosition = signal4,
		setScrubPosition = setScrubPosition,
		getIsReactionPickerOpen = signal5,
		setReactionPickerOpen = setReactionPickerOpen,
	}
end

return createMomentStore