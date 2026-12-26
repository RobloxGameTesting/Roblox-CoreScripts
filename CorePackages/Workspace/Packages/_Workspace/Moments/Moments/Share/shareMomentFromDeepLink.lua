local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsTypes = require(parent.MomentsTypes)

local copyMomentShareLink = require(script.Parent.copyMomentShareLink)
local fetchMomentsByIds = require(Moments.Stores.GetMomentsStore.fetchMomentsByIds)
local GetShareCountsStore = require(Moments.Stores.GetShareCountsStore)
local GetToastStore = require(Moments.Stores.GetToastStore)
local getLocalUserId = require(Moments.Utils.getLocalUserId)
local FFlagMomentsLinkCopiedOnce = require(Moments.Flags.FFlagMomentsLinkCopiedOnce)
local FFlagMomentsLinkCopiedOnlyWhenCopied = require(Moments.Flags.FFlagMomentsLinkCopiedOnlyWhenCopied)
local FFlagMomentsPostOutcomeShareAnalytics = require(Moments.Flags.FFlagMomentsPostOutcomeShareAnalytics)

local MomentStatus = MomentsTypes.Enums.MomentStatus
local ShareLinkTargetIdType = MomentsTypes.Enums.ShareLinkTargetIdType

local config = {
	shareLinkTitle = "Feature.Moments.Label.ShareLinkTitle",
	linkCopied = "Feature.Moments.Label.LinkCopied",
	linkCopyFailed = "Feature.Moments.Label.LinkCopyFailed",
}

local function findShareableMoment(feedItemId: string)
	local localUserId = getLocalUserId()
	if localUserId == nil then
		return nil
	end

	local success, result = pcall(function()
		return fetchMomentsByIds({ feedItemId }, ShareLinkTargetIdType.FeedItemId):expect()
	end)
	if not success or type(result) ~= "table" or type(result.moments) ~= "table" then
		return nil
	end

	for _, moment in result.moments do
		local recommendationMetadata = moment.recommendationMetadata
		if
			recommendationMetadata ~= nil
			and type(recommendationMetadata.feedItemId) == "string"
			and string.lower(recommendationMetadata.feedItemId) == feedItemId
			and moment.creatorId == localUserId
			and moment.isModerated ~= true
			and moment.status ~= MomentStatus.Deleted
		then
			return moment
		end
	end
	return nil
end

local function findShareableMomentWithReason(feedItemId: string)
	local localUserId = getLocalUserId()
	if localUserId == nil then
		return nil, "signed_out"
	end

	local success, result = pcall(function()
		return fetchMomentsByIds({ feedItemId }, ShareLinkTargetIdType.FeedItemId):expect()
	end)
	if not success or type(result) ~= "table" or type(result.moments) ~= "table" then
		return nil, "moment_fetch_failed"
	end

	local v
	for _, moment in result.moments do
		local recommendationMetadata = moment.recommendationMetadata
		if
			recommendationMetadata ~= nil
			and type(recommendationMetadata.feedItemId) == "string"
			and string.lower(recommendationMetadata.feedItemId) == feedItemId
		then
			local text = moment.creatorId ~= localUserId and "not_own"
				or moment.isModerated == true and "moderated"
				or moment.status == MomentStatus.Deleted and "deleted"
				or nil

			if text == nil then
				return moment, nil
			end
			v = v or text
		end
	end
	return nil, v or "not_found"
end

local function logShareResult(data, status: string, err: string?, feedItemId: string?, momentId: string?)
	local analytics = require(parent.MomentsCommon).Analytics

	analytics.fireAnalyticsEvent(analytics.EventNames.MomentPostOutcomeShareResult, {
		status = status,
		error = err,
		feedItemId = feedItemId,
		momentId = momentId,
		notificationSurface = data.surface,
		notificationId = data.notificationId,
		correlationId = data.correlationId,
		shareUniverseId = data.universeId,
	})
end

local function dismissMomentsTabLinkCopied()
	local toastStore = GetToastStore(false)
	for _, toast in toastStore.getToasts(false) do
		if toast.data.replaceKey == "MomentsLinkCopied" then
			toastStore.dismissToast(toast.id)
		end
	end
end

local function shareMomentFromDeepLink(data)
	task.spawn(function()
		local function notifyFailure()
			data.showAppToast(data.localize("Feature.Moments.Label.LinkCopyFailed"), false)
		end

		local feedItemId = data.feedItemId
		if feedItemId == nil or feedItemId == "" then
			data.showAppToast(data.localize(config.linkCopyFailed), false)

			if FFlagMomentsPostOutcomeShareAnalytics then
				logShareResult(data, "Failed", "missing_feed_item_id")
			end
			return
		end

		feedItemId = string.lower(feedItemId)

		local shareableMoment
		local err
		if FFlagMomentsPostOutcomeShareAnalytics then
			shareableMoment, err = findShareableMomentWithReason(feedItemId)
		else
			shareableMoment = findShareableMoment(feedItemId)
		end
		if shareableMoment == nil then
			data.showAppToast(data.localize(config.linkCopyFailed), false)

			if FFlagMomentsPostOutcomeShareAnalytics then
				local status = (err == "signed_out" or err == "moment_fetch_failed") and "Failed" or "NotShareable"

				logShareResult(data, status, err)
			end
			return
		end

		local result = copyMomentShareLink({
			momentId = shareableMoment.momentId,
			feedItemId = feedItemId,
			description = shareableMoment.metadata.description,
			title = data.localize("Feature.Moments.Label.ShareLinkTitle"),
		})
		if result == "Failed" then
			data.showAppToast(data.localize(config.linkCopyFailed), false)

			if FFlagMomentsPostOutcomeShareAnalytics then
				logShareResult(data, "Failed", "share_link_failed", feedItemId, shareableMoment.momentId)
			end
			return
		end

		GetShareCountsStore(false).markShared(shareableMoment.momentId)

		if not FFlagMomentsLinkCopiedOnlyWhenCopied or result == "Copied" then
			if FFlagMomentsLinkCopiedOnce then
				dismissMomentsTabLinkCopied()
			end
			data.showAppToast(data.localize("Feature.Moments.Label.LinkCopied"), FFlagMomentsLinkCopiedOnce)
		end
		if FFlagMomentsPostOutcomeShareAnalytics then
			logShareResult(
				data,
				result == "Copied" and "CopyRequested" or "ShareSheetRequested",
				nil,
				feedItemId,
				shareableMoment.momentId
			)
		end
	end)
end

return shareMomentFromDeepLink