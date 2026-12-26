local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)
local MomentsCommon = require(parent.MomentsCommon)
local FFlagMomentsRenderAvatarPostsInFeed = require(parent.SharedFlags).FFlagMomentsRenderAvatarPostsInFeed

local FeedTypes = require(Moments.Components.Feed.FeedTypes)
local AvatarMomentPostHydration = require(script.Parent.AvatarMomentPostHydration)

local Analytics = MomentsCommon.Analytics
local getAvatarPostPayload = AvatarMomentPostHydration.getAvatarPostPayload
local classifyPost = AvatarMomentPostHydration.classifyPost

local function hydrateAvatarMomentFeedItemsImpl(list, p)
	local clone = table.clone(list)
	local dict = {}

	for k, item in list do
		if item.kind ~= "moment" then
			continue
		end
		local postAsset = item.moment.postAsset
		if postAsset == nil or postAsset.isAvatar ~= true then
			continue
		end
		local postAssetId = postAsset.postAssetId
		if typeof(postAssetId) ~= "number" or postAssetId <= 0 then
			Analytics.fireAnalyticsEvent(Analytics.EventNames.AvatarMomentLoadFailed, {
				stage = "validatePostAssetId",
				momentId = item.moment.momentId,
				feedItemId = item.moment.recommendationMetadata.feedItemId,
			})
		else
			clone[k] = nil
			local success, result = pcall(p.getAndFetchPostAsset, postAssetId)
			if success then
				dict[k] = {
					item = item,
					postAssetId = postAssetId,
					result = result,
				}
			else
				Analytics.fireAnalyticsEvent(Analytics.EventNames.AvatarMomentLoadFailed, {
					stage = "fetchPostAsset",
					momentId = item.moment.momentId,
					feedItemId = item.moment.recommendationMetadata.feedItemId,
					postAssetId = tostring(postAssetId),
				})
			end
		end
	end
	for k, v in dict do
		local item = v.item
		local postAssetId = v.postAssetId
		local result = v.result
		local stage = "loadPostAsset"
		local success, result2 = pcall(function()
			local status = result.status(false)
			while status == "NotReady" do
				task.wait()
				status = result.status(false)
			end
			local data = result.data(false)
			if data == nil then
				return nil
			end
			stage = "extractAvatarPostPayload"
			local avatarPostPayload, v = getAvatarPostPayload(data)
			if avatarPostPayload == nil then
				stage = "findInlineScene"
				return nil
			end
			if v == nil then
				stage = "findOutfitAnnotation"
				return nil
			end
			stage = "classifyAvatarPost"
			return classifyPost(item, data, avatarPostPayload, v)
		end)
		if success and result2 ~= nil then
			clone[k] = result2
		else
			Analytics.fireAnalyticsEvent(Analytics.EventNames.AvatarMomentLoadFailed, {
				stage = stage,
				momentId = item.moment.momentId,
				feedItemId = item.moment.recommendationMetadata.feedItemId,
				postAssetId = tostring(postAssetId),
			})
		end
	end

	local result = {}
	for i = 1, #list do
		local entry = clone[i]
		if entry ~= nil then
			table.insert(result, entry)
		end
	end
	return result
end

local function hydrateAvatarMomentFeedItems(list, p)
	if FFlagMomentsRenderAvatarPostsInFeed then
		return hydrateAvatarMomentFeedItemsImpl(list, p)
	end
	return list
end

return hydrateAvatarMomentFeedItems