local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Players = game:GetService("Players")
local SharedFlags = require(parent.SharedFlags)
local MomentsTypes = require(parent.MomentsTypes)
local DataHydrationUtils = require(parent.DataHydration.DataHydrationUtils)
local GetModeratedItemsStore = require(Moments.Stores.GetModeratedItemsStore)
local GetDeletedMomentsStore = require(Moments.Stores.GetDeletedMomentsStore)
local GetMomentsStore = require(Moments.Stores.GetMomentsStore)
local MomentsGetMomentsCommentsStore =
	if SharedFlags.FFlagMomentsComments then require(parent.DataHydration.MomentsGetMomentsCommentsStore) else nil

local MomentsCreateSearchStore = require(parent.DataHydration.MomentsCreateSearchStore)
local MomentsGetMomentsTrendingStore = require(parent.DataHydration.MomentsGetMomentsTrendingStore)
local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)
local MomentSearchProvider = require(script.Parent.MomentSearchProvider)
local GetReactionsStore = require(Moments.Stores.GetReactionsStore)
local GetShareCountsStore = require(Moments.Stores.GetShareCountsStore)
local shouldShowMomentInFeed = require(Moments.Stores.GetMomentsStore.shouldShowMomentInFeed)

local function createMomentSearchProvider(store)
	local store2
	if typeof(store) == "table" then
		store2 = if typeof(store.searchAsync) == "function" then { store = store } else store
	else
		store2 = {}
	end

	local store3 = store2.store or MomentsCreateSearchStore()
	local trendingStore = store2.trendingStore or MomentsGetMomentsTrendingStore(false)
	local getSessionId = store2.getSessionId or function()
		return GetMomentsStore().getMomentsSessionId(false)
	end
	local momentsGetMomentsCommentsStore =
		if MomentsGetMomentsCommentsStore then MomentsGetMomentsCommentsStore(false) else nil

	local dict = {}
	local count = 0
	local flag = false

	local function clearRecommendations() -- 2 equivalent calls inferred from this helper
		dict = {}
		count += 1
	end

	local fn = DataHydrationUtils.observeLocalPlayerUserId(function()
		clearRecommendations() -- inferred equivalent call
	end)

	local function isEligible(moment)
		return shouldShowMomentInFeed(moment)
			and not GetModeratedItemsStore(false).getIsModerated(moment.momentId)(false)
			and table.find(GetDeletedMomentsStore(false).getDeletedIds(false), moment.momentId) == nil
			and not (moment.postAsset ~= nil and moment.postAsset.isAvatar == true)
	end

	return {
		searchAsync = function(p: string, p2: string?)
			local ownerGeneration
			if momentsGetMomentsCommentsStore then
				ownerGeneration = momentsGetMomentsCommentsStore.getOwnerGeneration(false)
			end
			local async = store3.searchAsync(p, p2)
			if momentsGetMomentsCommentsStore and ownerGeneration ~= nil and async.commentsByFeedItemId then
				momentsGetMomentsCommentsStore.upsertMomentComments(async.commentsByFeedItemId, ownerGeneration)
			end
			GetReactionsStore(false).setBatchReactionCounts(async.reactionsByMomentId or {})
			GetShareCountsStore(false).setBatchShareCounts(async.shareInfoByMomentId or {})
			local momentIds = {}
			for _, moment in async.moments do
				if isEligible(moment) then
					table.insert(momentIds, moment.momentId)
				end
			end
			return { momentIds = momentIds, nextCursor = async.nextCursor, reset = async.reset }
		end,
		fetchRecommendationsAsync = function()
			count += 1
			local thisCount = count
			local userId = if Players.LocalPlayer then Players.LocalPlayer.UserId else nil
			local ownerGeneration
			if SharedFlags.FFlagMomentsComments and momentsGetMomentsCommentsStore then
				ownerGeneration = momentsGetMomentsCommentsStore.getOwnerGeneration(false)
			end

			local success, message = trendingStore.getTrending(getSessionId(), nil):await()
			if flag or thisCount ~= count then
				error("recommendations request superseded")
			end
			local userId2 = if Players.LocalPlayer then Players.LocalPlayer.UserId else nil
			if userId ~= userId2 then
				error("recommendations request owner changed")
			end
			if not success then
				error(message)
			end

			GetReactionsStore(false).setBatchReactionCounts(message.reactionsByMomentId or {})
			GetShareCountsStore(false).setBatchShareCounts(message.shareInfoByMomentId or {})

			if
				SharedFlags.FFlagMomentsComments
				and momentsGetMomentsCommentsStore
				and ownerGeneration ~= nil
				and message.commentsByFeedItemId
			then
				momentsGetMomentsCommentsStore.upsertMomentComments(message.commentsByFeedItemId, ownerGeneration)
			end
			local momentIds = {}
			local momentsByMomentId = {}
			for _, moment in message.moments do
				if isEligible(moment) then
					momentsByMomentId[moment.momentId] = moment
					table.insert(momentIds, moment.momentId)
				end
			end
			dict = momentsByMomentId
			return { momentIds = momentIds }
		end,
		getMoment = function(key: string)
			local moment = store3.getMoment(key) or dict[key]
			return if moment ~= nil and isEligible(moment) then moment else nil
		end,
		getReactionCount = function(p: string)
			return GetReactionsStore(false).getTotalReactionCountForMoment(p)(false)
		end,
		dispose = function()
			if flag then
				return
			end
			flag = true
			clearRecommendations() -- inferred equivalent call
			fn()
			store3.dispose()
		end,
	}
end

return createMomentSearchProvider