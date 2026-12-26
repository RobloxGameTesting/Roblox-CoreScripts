local SearchResults = script:FindFirstAncestor("SearchResults")
local parent = SearchResults.Parent
local UniversalAppPolicy = require(parent.UniversalAppPolicy)

local FFlagSduiConditionalPropsAppPolicyCondition = require(parent.SharedFlags).FFlagSduiConditionalPropsAppPolicyCondition

local surface = {
	SearchOmnisearchExperiences = "SearchOmnisearchExperiences",
	SearchPowerSearch = "SearchPowerSearch",
	SearchMarketplace = "SearchMarketplace",
	SearchOmnisearchGameItems = "SearchOmnisearchGameItems",
	HomeRecommendedForYou = "HomeRecommendedForYou",
}

local functions = {
	[surface.SearchOmnisearchExperiences] = function(p)
		return p.getShowInContextPersonalizedRecommendationsSearchOmnisearchExperiences()
	end,
	[surface.SearchPowerSearch] = function(p)
		return p.getShowInContextPersonalizedRecommendationsSearchPowerSearch()
	end,
	[surface.SearchMarketplace] = function(p)
		return p.getShowInContextPersonalizedRecommendationsSearchMarketplace()
	end,
	[surface.SearchOmnisearchGameItems] = function(p)
		return p.getShowInContextPersonalizedRecommendationsSearchOmnisearchGameItems()
	end,
	[surface.HomeRecommendedForYou] = function(p)
		return p.getShowInContextPersonalizedRecommendationsHomeRecommendedForYou()
	end,
}

local function isInContextRecommendationsEnabled(p, key: string)
	local fn = functions[key]
	if fn == nil then
		return false
	end

	return FFlagSduiConditionalPropsAppPolicyCondition
		and p.getShowInContextPersonalizedRecommendationsSettings()
		and fn(p)
		or false
end

return {
	Surface = surface,
	isInContextRecommendationsEnabled = isInContextRecommendationsEnabled,
}