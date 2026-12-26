local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")

local parent = SduiCoreSystem.Parent
local SduiDataBindingContentType = require(SduiCoreSystem.ClientBinding.SduiDataBindingContentType)

local SharedFlags = require(parent.SharedFlags)
local FFlagSduiMarketplaceCatalogCategorySupport = SharedFlags.FFlagSduiMarketplaceCatalogCategorySupport
local FFlagSduiMarketplaceCatalogSortSupport = SharedFlags.FFlagSduiMarketplaceCatalogSortSupport
local FFlagSduiAddCollectibleItemDataHydration = SharedFlags.FFlagSduiAddCollectibleItemDataHydration
local FFlagSduiLeaderboardComponent = SharedFlags.FFlagSduiLeaderboardComponent
local FFlagSduiBuyRobuxHydration = SharedFlags.FFlagSduiBuyRobuxHydration
local FFlagSduiToggleGamePassVote = SharedFlags.FFlagSduiToggleGamePassVote

return {
	[SduiDataBindingContentType.badge] = { "badge_id" },
	[SduiDataBindingContentType.creator] = { "creator_key" },
	[SduiDataBindingContentType.universe] = { "universe_id" },
	[SduiDataBindingContentType.ageRecommendation] = { "universe_id" },
	[SduiDataBindingContentType.socialLink] = { "social_link_id" },
	[SduiDataBindingContentType.marketplaceCatalogCategory] =
		if FFlagSduiMarketplaceCatalogCategorySupport then { "marketplace_catalog_category_item_id" } else nil,

	[SduiDataBindingContentType.song] = { "song_id" },
	[SduiDataBindingContentType.marketplaceCatalogSort] =
		if FFlagSduiMarketplaceCatalogSortSupport then { "catalog_sort_id" } else nil,

	[SduiDataBindingContentType.gamePass] = { "game_pass_id" },
	[SduiDataBindingContentType.gamePassVote] = if FFlagSduiToggleGamePassVote then { "game_pass_id" } else nil,

	[SduiDataBindingContentType.gameDeveloperProduct] = { "developer_product_id" },
	[SduiDataBindingContentType.gameSubscription] = { "subscription_id" },
	[SduiDataBindingContentType.playability] = { "universe_id" },
	[SduiDataBindingContentType.universeUserVoteFeedbackMetadata] = { "root_place_id" },
	[SduiDataBindingContentType.userProfile] = { "user_id" },
	[SduiDataBindingContentType.collectibleItem] =
		if FFlagSduiAddCollectibleItemDataHydration then { "collectible_item_id" } else nil,

	[SduiDataBindingContentType.leaderboardStats] = if FFlagSduiLeaderboardComponent then { "stats_id" } else nil,

	[SduiDataBindingContentType.buyRobuxOneTimeProduct] = if FFlagSduiBuyRobuxHydration then { "product_id" } else nil,

	[SduiDataBindingContentType.buyRobuxSubscriptionProduct] =
		if FFlagSduiBuyRobuxHydration then { "product_id" } else nil,

	[SduiDataBindingContentType.buyRobuxPendingTransfer] =
		if FFlagSduiBuyRobuxHydration then { "transfer_request_id" } else nil,

	[SduiDataBindingContentType.buyRobuxBonusItem] = if FFlagSduiBuyRobuxHydration then { "bonus_id" } else nil,
}