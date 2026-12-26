local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsCommon = require(parent.MomentsCommon)

local default = require(parent.ExternalContentSharingProtocol).ExternalContentSharingProtocol.default

local Analytics = MomentsCommon.Analytics
local EventNames = Analytics.EventNames
local makeFeedActionFields = require(Moments.Analytics.makeFeedActionFields)
local fetchShareLink = require(script.Parent.fetchShareLink)
local GetShareCountsStore = require(Moments.Stores.GetShareCountsStore)
local GetToastStore = require(Moments.Stores.GetToastStore)
local readAppPolicy = require(script.Parent.readAppPolicy)
local FFlagMomentsLinkCopiedOnce = require(Moments.Flags.FFlagMomentsLinkCopiedOnce)
local FFlagMomentsLinkCopiedOnlyWhenCopied = require(Moments.Flags.FFlagMomentsLinkCopiedOnlyWhenCopied)

local function shareMoment(data)
	local momentId = data.momentId
	local strings = data.strings

	task.spawn(function()
		local function notifyFailure() -- 3 equivalent calls inferred from this helper
			GetToastStore(false).triggerToast({ title = strings.linkCopyFailed, text = "" })
		end

		if data.feedItemId == nil or data.feedItemId == "" then
			notifyFailure() -- inferred equivalent call
			return
		end

		local success, result = pcall(fetchShareLink, {
			momentId = momentId,
			feedItemId = data.feedItemId,
			description = data.description,
			title = strings.linkPreviewTitle,
		})
		if not success or not result then
			notifyFailure() -- inferred equivalent call
			return
		end

		local v = if FFlagMomentsLinkCopiedOnlyWhenCopied then false else nil
		local success2 = pcall(function()
			local appPolicy = readAppPolicy()
			local eligibleForCapturesFeature = appPolicy
				and appPolicy.EnableShareCaptureCTA
				and appPolicy.EligibleForCapturesFeature
				or false

			if not eligibleForCapturesFeature then
				default:setClipboardText({
					text = result,
					context = "MomentsFeed",
				})
				if FFlagMomentsLinkCopiedOnlyWhenCopied then
					v = true
				end
				return
			end

			default:shareUrl({
				url = result,
				context = "MomentsFeed",
			})
		end)

		if not success2 then
			notifyFailure() -- inferred equivalent call
			return
		end

		local shareCountsStore = GetShareCountsStore(false)
		shareCountsStore.markShared(momentId)

		if data.logAction then
			data.logAction({})
		end

		local feedActionFields = makeFeedActionFields(momentId, data.feedItemId, data.feedSessionId, "share")
		if feedActionFields then
			Analytics.fireAnalyticsEvent(EventNames.FeedShareButtonPressed, feedActionFields)
		end

		if not FFlagMomentsLinkCopiedOnlyWhenCopied or v then
			local toastStore = GetToastStore(false)
			toastStore.triggerToast({
				title = strings.linkCopied,
				text = "",
				replaceKey = FFlagMomentsLinkCopiedOnce and "MomentsLinkCopied" or nil,
			})
		end
	end)
end

return shareMoment