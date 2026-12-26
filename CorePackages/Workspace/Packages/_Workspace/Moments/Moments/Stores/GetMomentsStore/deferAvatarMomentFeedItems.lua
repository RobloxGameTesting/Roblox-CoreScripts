local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)
local MomentsCommon = require(parent.MomentsCommon)
local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)

local FeedTypes = require(Moments.Components.Feed.FeedTypes)
local AvatarMomentPostHydration = require(script.Parent.AvatarMomentPostHydration)

local Analytics = MomentsCommon.Analytics
local getAvatarPostPayload = AvatarMomentPostHydration.getAvatarPostPayload
local classifyPost = AvatarMomentPostHydration.classifyPost

local function hydrateAvatarMomentFeedItemFromPost(item, data, postAssetId: number)
	local stage = "extractAvatarPostPayload"
	local success, result = pcall(function()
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
	if success and result ~= nil then
		return result
	end
	Analytics.fireAnalyticsEvent(Analytics.EventNames.AvatarMomentLoadFailed, {
		stage = stage,
		momentId = item.moment.momentId,
		feedItemId = item.moment.recommendationMetadata.feedItemId,
		postAssetId = tostring(postAssetId),
	})
	return nil
end

local function deferAvatarMomentFeedItems(items, p)
	for k, item in items do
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
			local v = { item = nil }
			local lastData
			local v2 = v
			local cachedPostAsset = p.getCachedPostAsset(postAssetId)
			local signal, fn = Signals.createSignal(false)
			local done = false
			local function reportLoadFailure()
				if done then
					return
				end
				done = true
				Analytics.fireAnalyticsEvent(Analytics.EventNames.AvatarMomentLoadFailed, {
					stage = "loadPostAsset",
					momentId = item.moment.momentId,
					feedItemId = item.moment.recommendationMetadata.feedItemId,
					postAssetId = tostring(postAssetId),
				})
			end
			local computed = Signals.createComputed(function(p)
				if not signal(p) then
					return nil
				end
				local status = cachedPostAsset.status(p)
				if status == "NotReady" then
					return nil
				end
				local data = cachedPostAsset.data(p)
				if data == nil then
					reportLoadFailure()
					return v
				end
				if data ~= lastData then
					lastData = data
					v2 = {
						item = hydrateAvatarMomentFeedItemFromPost(item, data, postAssetId),
					}
				end
				return v2
			end)
			local function startLoading()
				if signal(false) then
					return
				end
				p.getAndFetchPostAsset(postAssetId)
				fn(true)
			end
			items[k] = {
				kind = "avatarMoment",
				moment = item.moment,
				deferred = {
					startLoading = startLoading,
					getLoadResult = computed,
				},
			}
		end
	end
end

return deferAvatarMomentFeedItems