local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Localization = require(parent.Localization)

local useLocalization = Localization.Hooks.useLocalization

local options = {
	postingSnackbar = "Feature.Moments.Label.PostFeedbackPostingSnackbar",
	postingTitle = "Feature.Moments.Label.PostFeedbackPostingTitle",
	postingBody = "Feature.Moments.Label.PostFeedbackPostingBody",
	postingBadge = "Feature.Moments.Label.PostFeedbackPostingBadge",
	moderatedBadge = "Feature.Moments.Label.PostFeedbackModeratedBadge",
	liveTitle = "Notifications.Moments.Title.MomentPostSuccess",
	liveBody = "Notifications.Moments.Body.MomentPostSuccess",
	failedTitle = "Notifications.Moments.Title.MomentPostFailed",
	failedBody = "Notifications.Moments.Body.MomentPostFailed",
	moderatedTitle = "Notifications.Moments.Title.MomentPostModerated",
	moderatedBody = "Notifications.Moments.Body.MomentPostModerated",
	share = "Feature.SocialShare.Action.Share",
	dismiss = "CommonUI.Messages.Action.Dismiss",
}

local function usePostFeedbackStrings()
	local localization = useLocalization(options)
	return {
		postingSnackbar = localization.postingSnackbar,
		postingTitle = localization.postingTitle,
		postingBody = localization.postingBody,
		moderatedTitle = localization.moderatedTitle,
		moderatedBody = localization.moderatedBody,
		postingBadge = localization.postingBadge,
		moderatedBadge = localization.moderatedBadge,
		liveTitle = localization.liveTitle,
		liveBody = localization.liveBody,
		failedTitle = localization.failedTitle,
		failedBody = localization.failedBody,
		share = localization.share,
		dismiss = localization.dismiss,
	}
end

return usePostFeedbackStrings