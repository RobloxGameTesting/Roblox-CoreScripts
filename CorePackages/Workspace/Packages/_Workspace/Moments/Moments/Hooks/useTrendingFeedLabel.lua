local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Localization = require(parent.Localization)

local useIsPersonalizedFeed = require(Moments.Hooks.useIsPersonalizedFeed)

local useLocalization = Localization.Hooks.useLocalization

local options = {
	recommended = "Feature.Moments.Label.FeedRecommended",
	trending = "Feature.Moments.Label.FeedTrending",
}

local dict = {
	recommended = "Recommended",
	trending = "Trending",
}

local function useTrendingFeedLabel()
	local localization = useLocalization(options)
	local key = useIsPersonalizedFeed() and "recommended" or "trending"
	local entry = localization[key]
	return if entry ~= nil and entry ~= "" then entry else dict[key]
end

return useTrendingFeedLabel