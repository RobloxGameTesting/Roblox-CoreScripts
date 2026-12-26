local PYMKCarousel = script:FindFirstAncestor("PYMKCarousel")
local parent = PYMKCarousel.Parent

local FriendsRecommendationsContextType = require(parent.DataHydration.FriendsRecommendationsContextType)
local recommendationContextType = require(PYMKCarousel.dependencies).RoduxFriends.Enums.RecommendationContextType

return nil