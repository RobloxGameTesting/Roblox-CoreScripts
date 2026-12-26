local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local Localization = require(parent.Localization)
local MomentsTypes = require(parent.MomentsTypes)

local FeedContext = require(Moments.Components.Feed.FeedContext)
local SignalActionType = require(Moments.Enums.SignalActionType)
local MomentContext = require(Moments.Components.Feed.Items.Moment.MomentContext)
local makeRecommendationAttribution = require(Moments.Analytics.makeRecommendationAttribution)

local shareMoment = require(script.Parent.shareMoment)

local useLocalization = Localization.Hooks.useLocalization

local options = {
	shareLinkTitle = "Feature.Moments.Label.ShareLinkTitle",
	linkCopied = "Feature.Moments.Label.LinkCopied",
	linkCopyFailed = "Feature.Moments.Label.LinkCopyFailed",
}

local function useShareMoment(p)
	local moment = MomentContext.useMoment()
	local momentId = moment.momentId
	local feed = React.useContext(FeedContext.FeedContext)

	local localization = useLocalization(options)

	local onShareActivated = React.useCallback(
		function()
			local recommendationAttribution = makeRecommendationAttribution(
				if p then p.recommendationMetadata else nil,
				nil,
				moment.store.getData(false).contentType
			)

			local logAction
			if recommendationAttribution and feed then
				logAction = function(p)
					return feed.logAction(SignalActionType.Share, recommendationAttribution, p)
				end
			end

			shareMoment({
				momentId = momentId,
				feedItemId = if p and p.recommendationMetadata then p.recommendationMetadata.feedItemId else nil,

				feedSessionId = if p and p.recommendationMetadata then p.recommendationMetadata.tracingId else nil,

				description = if p and p.metadata then p.metadata.description else nil,
				logAction = logAction,
				strings = {
					linkPreviewTitle = localization.shareLinkTitle,
					linkCopied = localization.linkCopied,
					linkCopyFailed = localization.linkCopyFailed,
				},
			})
		end,
		{
			momentId,
			p,
			feed,
			localization,
			moment.store,
		}
	)

	return { onShareActivated = onShareActivated }
end

return useShareMoment