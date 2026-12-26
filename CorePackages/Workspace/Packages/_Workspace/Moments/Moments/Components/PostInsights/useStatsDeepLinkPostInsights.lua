local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsTypes = require(parent.MomentsTypes)
local React = require(parent.React)
local Signals = require(parent.Signals)

local GetDeepLinkStore = require(Moments.Stores.GetDeepLinkStore)
local VerticalPager = require(Moments.Components.VerticalPager)
local createMomentStore = require(Moments.Components.Feed.Items.Moment.createMomentStore)
local getPostInsightsPageStore = require(Moments.Components.PostInsights.getPostInsightsPageStore)

local function useStatsDeepLinkPostInsights(moment, p, flag: boolean)
	local getIsActive = VerticalPager.usePagerItem().getIsActive

	local recommendationMetadata = moment.recommendationMetadata
	local feedItemId = if recommendationMetadata ~= nil then recommendationMetadata.feedItemId else nil

	React.useEffect(function()
		if not flag or p == nil or feedItemId == nil or feedItemId == "" then
			return nil
		end
		local momentStore = p
		local feedItemId2 = feedItemId
		local deepLinkStore = GetDeepLinkStore()
		return Signals.createEffect(function(p)
			if deepLinkStore.getPendingStatsFeedItemId(p) ~= feedItemId2 or not getIsActive(p) then
				return
			end
			if deepLinkStore.takeStatsTarget(feedItemId2) then
				getPostInsightsPageStore(false).open({ moment = moment, momentStore = momentStore })
			end
		end)
	end, { flag, p or false, feedItemId or false, getIsActive, moment })
end

return useStatsDeepLinkPostInsights