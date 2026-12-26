local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local MomentsCommon = require(parent.MomentsCommon)
local SharedFlags = require(parent.SharedFlags)
local MomentsGetMomentsCommentsStore = require(parent.DataHydration.MomentsGetMomentsCommentsStore)
local FFlagMomentsComments = SharedFlags.FFlagMomentsComments
local FFlagMomentsCommentsIxpEnabled = SharedFlags.FFlagMomentsCommentsIxpEnabled

local useVerticalPager = require(Moments.Components.VerticalPager).useVerticalPager
local usePagerItem = require(Moments.Components.VerticalPager).usePagerItem
local useFeedOptional = require(Moments.Components.Feed.FeedContext).useFeedOptional
local FStringMomentsCommentsIxpLayer = require(Moments.Flags.FStringMomentsCommentsIxpLayer)
local FFlagMomentsCommentsCountAnalytics = require(Moments.Flags.FFlagMomentsCommentsCountAnalytics)
local makeCommentCountFields = require(Moments.Analytics.makeCommentCountFields)
local MomentImpressionMemory = require(Moments.Components.Feed.Items.Moment.MomentImpressionMemory)
local FFlagMomentsFixOverlayRemountImpressions = require(Moments.Flags.FFlagMomentsFixOverlayRemountImpressions)

local function useCommentActionImpression(flag: boolean)
	local verticalPager = useVerticalPager()
	local pagerItem = usePagerItem()
	local feedOptional = useFeedOptional()
	local item = pagerItem.item

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return item ~= nil and verticalPager.store.getCurrentItem(p) == item
		end)
	end, { verticalPager, item })
	local signalState = SignalsReact.useSignalState(computed)
	local isActiveFeed = flag and signalState and feedOptional ~= nil and feedOptional.isActiveFeed

	local ref = if FFlagMomentsFixOverlayRemountImpressions
		then MomentImpressionMemory.useImpressionRef("commentAction")
		else React.useRef(false)

	React.useEffect(function()
		local current = ref.current
		ref.current = isActiveFeed
		if not isActiveFeed or current or item == nil or item.kind ~= "moment" then
			return
		end

		local moment = item.moment
		local recommendationMetadata = moment.recommendationMetadata
		local feedItemId = if recommendationMetadata ~= nil then recommendationMetadata.feedItemId else nil
		if FFlagMomentsComments and feedItemId ~= nil and feedItemId ~= "" then
			local commentCountFields = {}
			if FFlagMomentsCommentsCountAnalytics then
				commentCountFields = makeCommentCountFields(
					MomentsGetMomentsCommentsStore(false).getCachedMomentComments(feedItemId).data(false)
				)
			end
			commentCountFields.feedItemId = feedItemId
			MomentsCommon.Analytics.fireAnalyticsEvent(
				MomentsCommon.Analytics.EventNames.MomentCommentActionButtonImpression,
				commentCountFields
			)
		end
		if FFlagMomentsCommentsIxpEnabled then
			MomentsCommon.Utils.logMomentsLayerExposure(FStringMomentsCommentsIxpLayer)
		end
	end, { isActiveFeed, item })
end

return useCommentActionImpression