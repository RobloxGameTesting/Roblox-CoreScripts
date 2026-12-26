local PYMKCarousel = script:FindFirstAncestor("PYMKCarousel")
local parent = PYMKCarousel.Parent

return game:DefineFastFlag("PYMKCarouselSettingsMenuEnabled", false)
	and require(parent.SharedFlags).FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint