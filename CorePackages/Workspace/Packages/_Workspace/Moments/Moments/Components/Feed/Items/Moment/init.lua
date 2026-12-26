local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local FeedTypes = require(Moments.Components.Feed.FeedTypes)
local MomentItem = require(script.MomentItem)
local MomentItemSkeleton = require(script.MomentItemSkeleton)

local createMomentStore = require(script.createMomentStore)

local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)
local SharedFlags = require(parent.SharedFlags)
local FFlagMomentsServeEDPVideos = SharedFlags.FFlagMomentsServeEDPVideos
local FFlagMomentsOptimisticProfilePending = SharedFlags.FFlagMomentsOptimisticProfilePending
local FFlagMomentsHideOfficialContentLabel = SharedFlags.FFlagMomentsHideOfficialContentLabel
local FStringMomentsOfficialContentCreatorIds = require(Moments.Flags.FStringMomentsOfficialContentCreatorIds)
local parseUserAllowList = require(Moments.Utils.parseUserAllowList)

local GetMomentsPreferencesStore = require(Moments.Stores.GetMomentsPreferencesStore)
local GetFFlagMomentsRenderPostAssets = require(parent.MomentsCommon.GetFFlagMomentsRenderPostAssets)
local FFlagMomentsAvatarLookTryOn = SharedFlags.FFlagMomentsAvatarLookTryOn
local makeRecommendationAttribution = require(Moments.Analytics.makeRecommendationAttribution)
local toMediaItem = require(Moments.Components.Feed.Media.toMediaItem)
local Comments = require(Moments.Components.Comments)

local MomentMediaView = MomentsCommon.Media.MomentMediaView

local function momentAttribution(moment) -- 1 equivalent call inferred from this helper
	if moment == nil then
		return nil
	end
	return makeRecommendationAttribution(moment.recommendationMetadata, moment)
end

local function createMediaSurface(moment)
	local mediaItem = toMediaItem({
		kind = "moment",
		moment = moment,
	})
	if mediaItem == nil then
		return nil
	end

	return React.createElement(MomentMediaView, {
		momentId = mediaItem.momentId,
		posterContent = mediaItem.posterContent,
		showLoadingSkeleton = mediaItem.captureType == Enum.CaptureType.Video,
		suppressTapToToggle = true,

		getScaleType = GetMomentsPreferencesStore(false).getMediaScaleType,
	})
end

local v = {
	kind = "moment",

	getKey = function(p)
		local moment = p.moment
		local recommendationMetadata = moment.recommendationMetadata
		if recommendationMetadata and recommendationMetadata.feedItemId and recommendationMetadata.feedItemId ~= "" then
			return recommendationMetadata.feedItemId
		end

		return moment.momentId
	end,

	getAttribution = function(p)
		return momentAttribution(p.moment)
	end,

	render = function(p, _: number)
		local moment = p.moment

		if moment == nil then
			return nil
		end

		local mediaSurface
		if not GetFFlagMomentsRenderPostAssets() then
			local mediaItem = toMediaItem(p)
			if mediaItem ~= nil then
				mediaSurface = React.createElement(MomentMediaView, {
					momentId = mediaItem.momentId,
					posterContent = mediaItem.posterContent,
					showLoadingSkeleton = mediaItem.captureType == Enum.CaptureType.Video,
					suppressTapToToggle = true,

					getScaleType = GetMomentsPreferencesStore(false).getMediaScaleType,
				})
			end
		end

		local recommendationMetadata = moment.recommendationMetadata
		local momentAttribution2 = momentAttribution(moment) -- inferred equivalent call
		local isInfluencer = moment.metadata.partnerUploadType == "influencer"
		local data = {
			kind = "experience",
			momentId = moment.momentId,
			creatorId = moment.creatorId,
			placeId = moment.metadata.placeId or 0,
			universeId = moment.metadata.universeId or 0,
			outfitId = if FFlagMomentsAvatarLookTryOn then moment.metadata.outfitId else nil,
			isSponsored = isInfluencer,
			isOfficialContent = if FFlagMomentsHideOfficialContentLabel
				then moment.creatorId ~= nil and parseUserAllowList(
					FStringMomentsOfficialContentCreatorIds,
					moment.creatorId
				)
				else nil,

			description = moment.metadata.description,
			isModerated = moment.isModerated == true,
			isPending = FFlagMomentsOptimisticProfilePending
				and moment.status == MomentsTypes.Enums.MomentStatus.Pending,
			commentCount =
				if SharedFlags.FFlagMomentsComments then Comments.getSeededCommentCount(moment.comments) else nil,

			feedItemId = if recommendationMetadata ~= nil then recommendationMetadata.feedItemId else nil,
			feedSessionId = if recommendationMetadata ~= nil then recommendationMetadata.tracingId else nil,
			contentType = if momentAttribution2 ~= nil then momentAttribution2.contentType else nil,
		}

		local content = React.createElement(MomentItem, {
			data = data,
			mediaSurface = mediaSurface,
			renderMediaSurface = if GetFFlagMomentsRenderPostAssets() then createMediaSurface else nil,

			moment = moment,
		})

		if FFlagMomentsServeEDPVideos and moment.entityType == "edpVideo" then
			local EdpVideoEligibilityContainer = require(script.EdpVideoEligibility.EdpVideoEligibilityContainer)
			return React.createElement(EdpVideoEligibilityContainer, {
				momentId = moment.momentId,
				universeId = moment.metadata.universeId,
				content = content,
				loadingContent = React.createElement(MomentItemSkeleton),
			})
		end

		return content
	end,
}

local v2 = {
	kind = "skeleton",

	getKey = function(_): string
		return "__feed_skeleton__"
	end,

	getAttribution = function(_)
		return nil
	end,

	render = function(_, _: number)
		return React.createElement(MomentItemSkeleton)
	end,
}

return { v, v2 }