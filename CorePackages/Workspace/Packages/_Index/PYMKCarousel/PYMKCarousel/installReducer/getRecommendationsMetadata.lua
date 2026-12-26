local PYMKCarousel = script:FindFirstAncestor("PYMKCarousel")
local dependencies = require(PYMKCarousel.dependencies)

local SocialLibraries = dependencies.SocialLibraries
local getDeepValue = SocialLibraries.Dictionary.getDeepValue

local function getRecommendationsMetadata(p, p2: string)
	return getDeepValue(p, string.format("metadata.%s", p2)) or {}
end

return getRecommendationsMetadata