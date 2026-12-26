local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)
local Promise = require(parent.Promise)
local SharedFlags = require(parent.SharedFlags)

local Feed = require(Moments.Components.Feed)
local Analytics = MomentsCommon.Analytics
local RecommendationSource = MomentsCommon.Analytics.RecommendationSource

local MomentsGetMomentsUserStore = require(parent.DataHydration.MomentsGetMomentsUserStore)
local MomentsGetPostAssetStore = require(parent.DataHydration.MomentsGetPostAssetStore)
local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)
local createPendingFeedGetter = require(script.Parent.createPendingFeedGetter)
local fetchMomentsByIds = require(script.Parent.fetchMomentsByIds)
local deferAvatarMomentFeedItems = require(script.Parent.deferAvatarMomentFeedItems)
local hydrateAvatarMomentFeedItems = require(script.Parent.hydrateAvatarMomentFeedItems)
local shouldShowMomentInFeed = require(script.Parent.shouldShowMomentInFeed)
local reportUnavailableFeedItem = require(script.Parent.reportUnavailableFeedItem)
local GetReactionsStore = require(Moments.Stores.GetReactionsStore)
local GetShareCountsStore = require(Moments.Stores.GetShareCountsStore)
local GetDeletedMomentsStore = require(Moments.Stores.GetDeletedMomentsStore)
local FFlagMomentsOptimisticProfilePending = SharedFlags.FFlagMomentsOptimisticProfilePending
local FFlagMomentsRemoveDeletedFromProfile = SharedFlags.FFlagMomentsRemoveDeletedFromProfile
local FFlagMomentsComments = SharedFlags.FFlagMomentsComments
local FFlagProfileRenderAvatarMoments = SharedFlags.FFlagProfileRenderAvatarMoments
local FFlagMomentsDeferAvatarPostsHydration = SharedFlags.FFlagMomentsDeferAvatarPostsHydration
local FFlagMomentsStatsDeepLink = SharedFlags.FFlagMomentsStatsDeepLink

local ShareLinkTargetIdType = MomentsTypes.Enums.ShareLinkTargetIdType

local MomentsGetMomentsCommentsStore =
	if FFlagMomentsComments then require(parent.DataHydration.MomentsGetMomentsCommentsStore) else nil

local function defaultFetchStatsMoment(p: string)
	return Promise.resolve():andThen(function()
		return fetchMomentsByIds({ p }, ShareLinkTargetIdType.FeedItemId)
	end)
end

local function loadStatsMoment(fetchStatsMoment, statsFeedItemId: string, statsMomentFetchTimeoutSeconds: number)
	local result = fetchStatsMoment(statsFeedItemId):catch(function()
		return nil
	end)
	local promise = Promise.delay(statsMomentFetchTimeoutSeconds):andThen(function()
		return nil
	end)
	local success, result2 = Promise.race({ result, promise }):await()
	if success and type(result2) == "table" then
		return result2
	end
	return nil
end

local function mergeCommentsByFeedItemId(options, commentsByFeedItemId) -- 1 equivalent call inferred from this helper
	if commentsByFeedItemId == nil then
		return options
	end
	local options2 = options or {}
	for k, comment in commentsByFeedItemId do
		options2[k] = comment
	end
	return options2
end

local function findMomentForFeedItem(items, statsFeedItemId: string)
	for k, item in items do
		if
			(item.kind == "moment" or item.kind == "avatarMoment")
			and item.moment.recommendationMetadata.feedItemId == statsFeedItemId
		then
			return k, item.moment.momentId
		end
	end
	return nil, nil
end

local function createUserMomentsFeedSource(creatorId: number, options)
	local options2 = options or {}
	local userStore = if options2.userStore ~= nil then options2.userStore else MomentsGetMomentsUserStore(false)
	local commentsStore
	if FFlagMomentsComments then
		commentsStore = options2.commentsStore
		if commentsStore == nil and MomentsGetMomentsCommentsStore ~= nil then
			commentsStore = MomentsGetMomentsCommentsStore(false)
		end
	end

	local postAssetStore =
		if FFlagProfileRenderAvatarMoments then options2.postAssetStore or MomentsGetPostAssetStore(false) else nil

	local initialIndex = options2.initialIndex
	local statsFeedItemId = if FFlagMomentsStatsDeepLink then options2.statsFeedItemId else nil

	local currentMomentId

	local function loadStatsFeedItem(statsFeedItemId: string)
		local statsMoment = loadStatsMoment(
			options2.fetchStatsMoment or defaultFetchStatsMoment,
			statsFeedItemId,
			options2.statsMomentFetchTimeoutSeconds or 20
		)
		if statsMoment == nil then
			return nil, nil
		end

		local deletedIds
		if FFlagMomentsRemoveDeletedFromProfile or FFlagMomentsOptimisticProfilePending then
			deletedIds = GetDeletedMomentsStore(false).getDeletedIds(false)
		end

		local list = {}
		for _, moment in statsMoment.moments do
			if
				moment.recommendationMetadata.feedItemId == statsFeedItemId
				and moment.creatorId == creatorId
				and shouldShowMomentInFeed(moment)
				and (deletedIds == nil or table.find(deletedIds, moment.momentId) == nil)
			then
				table.insert(list, { kind = "moment", moment = moment })
				break
			end
		end
		if FFlagProfileRenderAvatarMoments and postAssetStore ~= nil then
			if FFlagMomentsDeferAvatarPostsHydration then
				deferAvatarMomentFeedItems(list, postAssetStore)
			else
				list = hydrateAvatarMomentFeedItems(list, postAssetStore)
			end
		end
		local item = list[1]
		if item == nil then
			return nil, nil
		end
		GetReactionsStore(false).setBatchReactionCounts(statsMoment.reactionsByMomentId or {})
		GetShareCountsStore(false).setBatchShareCounts(statsMoment.shareInfoByMomentId or {})
		return item, statsMoment.commentsByFeedItemId
	end

	return {
		id = `profile:{creatorId}`,
		initialMomentId = if FFlagMomentsOptimisticProfilePending then options2.initialMomentId else nil,
		getPendingItems =
			if FFlagMomentsOptimisticProfilePending then createPendingFeedGetter(creatorId, userStore) else nil,

		recommendationSource = RecommendationSource.Profile,

		fetchAsync = function(p)
			local ownerGeneration = if commentsStore ~= nil then commentsStore.getOwnerGeneration(false) else nil

			local v
			local items = {}
			local nextCursor = p
			local flag = p == nil
			local statsFeedItemId2
			if FFlagMomentsStatsDeepLink and flag then
				statsFeedItemId2 = statsFeedItemId
			end

			local initialMomentId
			if FFlagMomentsStatsDeepLink and flag then
				currentMomentId = nil
			end

			repeat
				local success, message = userStore.getUserMoments(creatorId, nextCursor):await()
				if not success then
					error(message)
				end

				local items2 = if FFlagProfileRenderAvatarMoments then {} else nil
				if message.commentsByFeedItemId ~= nil then
					v = v or {}
					for k, comment in message.commentsByFeedItemId do
						v[k] = comment
					end
				end
				GetReactionsStore(false).setBatchReactionCounts(message.reactionsByMomentId or {})
				GetShareCountsStore(false).setBatchShareCounts(message.shareInfoByMomentId or {})

				local deletedIds
				if FFlagMomentsRemoveDeletedFromProfile or FFlagMomentsOptimisticProfilePending then
					deletedIds = GetDeletedMomentsStore(false).getDeletedIds(false)
				end

				for _, moment in message.moments do
					Analytics.reportMomentsFeedItemsReceived(RecommendationSource.Profile)

					if FFlagMomentsStatsDeepLink and currentMomentId ~= nil and moment.momentId == currentMomentId then
						continue
					end

					local hasIndex = deletedIds ~= nil and table.find(deletedIds, moment.momentId) ~= nil
					local result = shouldShowMomentInFeed(moment)
					if not hasIndex and result then
						table.insert(if items2 ~= nil then items2 else items, {
							kind = "moment",
							moment = moment,
						})
					elseif hasIndex then
						Analytics.reportMomentsFeedItemFiltered("deleted", RecommendationSource.Profile)
					else
						reportUnavailableFeedItem(moment, RecommendationSource.Profile)
					end
				end

				if FFlagProfileRenderAvatarMoments and items2 ~= nil then
					if FFlagMomentsDeferAvatarPostsHydration then
						if postAssetStore ~= nil then
							deferAvatarMomentFeedItems(items2, postAssetStore)
						end
					elseif postAssetStore ~= nil then
						items2 = hydrateAvatarMomentFeedItems(items2, postAssetStore)
					end

					for _, item in items2 do
						table.insert(items, item)
					end
				end
				nextCursor = message.nextCursor

				local v2 = flag and initialIndex ~= nil and #items < initialIndex and nextCursor ~= nil
			until not v2

			if FFlagMomentsStatsDeepLink and statsFeedItemId2 ~= nil then
				local moment
				moment, initialMomentId = findMomentForFeedItem(items, statsFeedItemId2)
				local item

				if moment ~= nil then
					item = table.remove(items, moment)
				else
					local commentsByFeedItemId
					item, commentsByFeedItemId = loadStatsFeedItem(statsFeedItemId2)
					if item ~= nil then
						local _, momentId = findMomentForFeedItem({ item }, statsFeedItemId2)
						initialMomentId = momentId
						v = mergeCommentsByFeedItemId(v, commentsByFeedItemId) -- inferred equivalent call
					end
				end
				if item ~= nil and initialMomentId ~= nil then
					table.insert(items, 1, item)
					currentMomentId = initialMomentId
				end

				statsFeedItemId = nil
			end

			local onAccepted

			if FFlagMomentsComments and commentsStore ~= nil and ownerGeneration ~= nil and v ~= nil then
				local currentCommentsStore = commentsStore

				local v2 = v
				onAccepted = function()
					currentCommentsStore.upsertMomentComments(v2, ownerGeneration)
				end
			end

			if FFlagMomentsStatsDeepLink and statsFeedItemId2 ~= nil and initialMomentId == nil then
				local onStatsTargetUnavailable = options2.onStatsTargetUnavailable
				local fn = onAccepted
				onAccepted = function()
					if fn ~= nil then
						fn()
					end
					if onStatsTargetUnavailable ~= nil then
						onStatsTargetUnavailable()
					end
				end
			end

			return {
				items = items,
				initialMomentId = initialMomentId,
				nextCursor = nextCursor,
				onAccepted = onAccepted,
			}
		end,
	}
end

return createUserMomentsFeedSource