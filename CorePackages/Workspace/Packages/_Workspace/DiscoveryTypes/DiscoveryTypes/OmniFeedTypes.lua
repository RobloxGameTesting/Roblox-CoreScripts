local DiscoveryTypes = script:FindFirstAncestor("DiscoveryTypes")
local parent = DiscoveryTypes.Parent

local FFlagEnableTopSongsSort = require(parent.SharedFlags).FFlagEnableTopSongsSort

return {
	GenreExplorer = "GenreExplorerLabel",
	Carousel = "Carousel",
	AvatarCarousel = "AvatarCarousel",
	UserInfo = "UserInfo",
	FriendCarousel = "FriendCarousel",
	FriendRecommendationCarousel = "FriendRecommendationCarousel",
	HomeGameGrid = "SortlessGrid",
	JoinYourFriendsCarousel = "JoinYourFriendsCarousel",
	ServerDrivenUi = "sdui",
	ServerDrivenUiV2 = "SduiV2",
	SearchGameGrid = "SearchGameGrid",
	SearchText = "SearchText",
	UpsellCard = "UpsellCard",
	Prompts = "Prompts",
	UserSearchGrid = "UserSearchGrid",
	Pills = "Pills",
	SearchPillCarousel = "SearchPillCarousel",
	SongCarousel = FFlagEnableTopSongsSort and "SongCarousel" or nil,
}