local DiscoveryTypes = script:FindFirstAncestor("DiscoveryTypes")

local parent = DiscoveryTypes.Parent
local FFlagLuaAppEnableNxMRoduxApportioning = require(parent.SharedFlags).FFlagLuaAppEnableNxMRoduxApportioning

return {
	Game = "Game",
	CatalogAsset = "CatalogAsset",
	CatalogBundle = "CatalogBundle",
	RecommendedFriend = "RecommendedFriend",
	GameCoPlay = "GameCoPlay",
	TrendingSearches = "TrendingSearches",
	Song = "Song",
	AdLink = FFlagLuaAppEnableNxMRoduxApportioning and "AdLink" or nil,
}