local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent
local AppUserLayers = require(parent.ExperimentLayers).AppUserLayers

return {
	TrendingWidget = AppUserLayers.AvatarMarketplaceALGOONLYTrendingWidget,
	ThemedAvatarItemsWidget = AppUserLayers.AvatarMarketplaceALGOONLYThematicWidget,
	PersonalizedAvatarLooksWidget = AppUserLayers.AvatarMarketplaceALGOONLYAvatarWidget,
	PopularAmongFriendsWidget = AppUserLayers.AvatarMarketplaceALGOONLYFriendsWidget,
	CurationWidget = AppUserLayers.AvatarMarketplaceALGOONLYCurationWidget,
}