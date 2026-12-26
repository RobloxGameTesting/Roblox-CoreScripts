local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local FoundationCloudAssets = require(parent.FoundationCloudAssets)
local Localization = require(parent.Localization)
local React = require(parent.React)

local FeedMessageView = require(Moments.Components.Feed.FeedMessageView)
local useIsPersonalizedFeed = require(Moments.Hooks.useIsPersonalizedFeed)

local useLocalization = Localization.Hooks.useLocalization

local options = {
	emptyTitle = "Feature.Moments.Label.FollowingEmptyTitle",
	emptyBodyRecommended = "Feature.Moments.Description.FollowingEmptyBodyRecommended",
	emptyBodyTrending = "Feature.Moments.Description.FollowingEmptyBodyTrending",
	emptyActionRecommended = "Feature.Moments.Action.ViewRecommended",
	emptyActionTrending = "Feature.Moments.Action.ViewTrending",
	caughtUpTitle = "Feature.Moments.Label.FollowingCaughtUpTitle",
	caughtUpBody = "Feature.Moments.Description.FollowingCaughtUpBody",
	caughtUpAction = "Feature.Moments.Action.ViewOtherFeed",
}

local dict = {
	emptyTitle = "Follow creators to view their Moments",
	emptyBodyRecommended = "Enjoy Moments from your favorites after you follow a few creators. View recommended to find some.",
	emptyBodyTrending = "Enjoy Moments from your favorites after you follow a few creators. View trending to find some.",
	emptyActionRecommended = "View recommended",
	emptyActionTrending = "View trending",
	caughtUpTitle = "You're caught up for now",
	caughtUpBody = "You've watched all the new Moments in this feed. Switch feeds to view more.",
	caughtUpAction = "View other feed",
}

FoundationCloudAssets.preloadAsset("pictograms/magnifyglassperson")

local function FollowingFeedState(props)
	local localization = useLocalization(options)
	local isPersonalizedFeed = useIsPersonalizedFeed()

	local function text(key: string) -- 3 equivalent calls inferred from this helper
		local entry = localization[key]
		return if entry ~= nil and entry ~= "" then entry else dict[key]
	end

	local isEmpty = props.variant == "empty"
	local text2 = isPersonalizedFeed and "emptyBodyRecommended" or "emptyBodyTrending"
	local text3 = isPersonalizedFeed and "emptyActionRecommended" or "emptyActionTrending"
	return React.createElement(FeedMessageView, {
		LayoutOrder = props.LayoutOrder,
		iconName = if isEmpty then nil else "icons/brands/moments_large",
		tilted = true,
		pictogram = isEmpty and "pictograms/magnifyglassperson" or nil,
		title = text(isEmpty and "emptyTitle" or "caughtUpTitle"), -- inferred equivalent call
		description = text(if isEmpty then text2 else "caughtUpBody"), -- inferred equivalent call
		primaryAction = {
			text = text(if isEmpty then text3 else "caughtUpAction"), -- inferred equivalent call
			onActivated = props.onViewRecommended,
			testId = "--moments-following-view-recommended",
		},
		testId = isEmpty and "--moments-following-empty" or "--moments-following-caught-up",
	})
end

return FollowingFeedState