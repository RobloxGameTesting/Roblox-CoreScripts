local PYMKCarousel = script:FindFirstAncestor("PYMKCarousel")
local dependencies = require(PYMKCarousel.dependencies)
local RoduxFriends = dependencies.RoduxFriends
local RecommendationContextType = RoduxFriends.Enums.RecommendationContextType
local OmniTypes = require(PYMKCarousel.Common.OmniTypes)
local Constants = require(PYMKCarousel.Common.Constants)

local recommendedFriendSort = {
	topicId = "topicId3",
	treatmentType = "FriendRecommendationCarousel",
	topic = "",
	recommendations = {
		[1] = {
			contentId = "RecommendedFriend1",
			contentType = "RecommendedFriend",
			contentMetadata = {
				rank = "10",
				recommendationRequestId = "recommendationSessionId",
				hasPendingFriendRequest = Constants.BE_FALSE_VALUE,
			},
		},
		[2] = {
			contentId = "RecommendedFriend2",
			contentType = "RecommendedFriend",
			contentMetadata = {
				rank = "5",
				mutualFriendsCount = "5",
				contextType = RecommendationContextType.MutualFriends.rawValue(),
				recommendationRequestId = "recommendationSessionId",
				hasPendingFriendRequest = Constants.BE_TRUE_VALUE,
			},
		},
		[3] = {
			contentId = "RecommendedFriend3",
			contentType = "RecommendedFriend",
			contentMetadata = {
				rank = "8",
				contextType = RecommendationContextType.Frequents.rawValue(),
				recommendationRequestId = "recommendationSessionId",
				hasPendingFriendRequest = Constants.BE_FALSE_VALUE,
			},
		},
		[4] = {
			contentStringId = "RecommendedFriend4",
			contentId = "",
			contentType = "RecommendedFriend",
			contentMetadata = {
				rank = "1",
				contextType = RecommendationContextType.Contacts.rawValue(),
				recommendationRequestId = "recommendationSessionId",
				hasPendingFriendRequest = Constants.BE_FALSE_VALUE,
			},
		},
	},
}

local v = {
	RecommendedFriend1 = {
		userName = "userName1",
		mutualFriendDisplayName = {},
		displayName = "displayName1",
		userId = "RecommendedFriend1",
		contextType = RecommendationContextType.Frequents.rawValue(),
	},
	RecommendedFriend2 = {
		userName = "userName2",
		mutualFriendDisplayName = {},
		displayName = "displayName2",
		userId = "RecommendedFriend2",
		contextType = RecommendationContextType.None.rawValue(),
	},
	RecommendedFriend3 = {
		userName = "userName3",
		mutualFriendDisplayName = {},
		displayName = "displayName3",
		userId = "RecommendedFriend3",
		contextType = "NotCorrect",
	},
	RecommendedFriend4 = {
		AvatarThumbnailUrl = "AvatarImageUrl",
		ContactId = "ContactId",
		ContactName = "ContactName",
		HeadshotThumbnailUrl = "HeadshotImageUrl",
		contextType = RecommendationContextType.Contacts.rawValue(),
		mutualFriendDisplayName = {},
		userId = "0",
	},
}

local list = {
	[1] = {
		topicId = "topicId1",
		treatmentType = "Carousel",
		topic = "TopicGames1",
		recommendations = {
			[1] = {
				contentId = "Game1",
				contentType = "Game",
				contentMetadata = {},
			},
			[2] = {
				contentId = "Game2",
				contentType = "Game",
				contentMetadata = {},
			},
		},
	},
	[2] = {
		topicId = "topicId2",
		treatmentType = "Carousel",
		topic = "TopicGames2",
		recommendations = {
			[1] = {
				contentId = "Game3",
				contentType = "Game",
				contentMetadata = {},
			},
		},
	},
}

local Game = {
	Game1 = {
		universeId = "universeId1",
		name = "name1",
		totalUpVotes = 123,
		totalDownVotes = 123,
		placeId = "placeId1",
		playerCount = 123,
	},
	Game2 = {
		universeId = "universeId2",
		name = "name2",
		totalUpVotes = 123,
		totalDownVotes = 123,
		placeId = "placeId2",
		playerCount = 123,
	},
	Game3 = {
		universeId = "universeId3",
		name = "name3",
		totalUpVotes = 123,
		totalDownVotes = 123,
		placeId = "placeId3",
		playerCount = 123,
	},
}

return {
	withoutContent = {
		type = "AddOmniRecommendations",
		recommendationsId = "recommendationsId",
		pageType = "Home",
		sortsExpirationTime = 2434324,
		recommendations = {},
	},
	withRecommendedFriends = {
		type = "AddOmniRecommendations",
		recommendationsId = "recommendationsId",
		pageType = "Home",
		sortsExpirationTime = 2434324,
		recommendations = {
			Home = {
				omniSessionId = "omniSessionId1",
				sorts = {
					[1] = list[1],
					[2] = list[2],
					[3] = recommendedFriendSort,
				},
				metadata = {
					CatalogAsset = {},
					CatalogBundle = {},
					RecommendedFriend = v,
					Game = Game,
				},
			},
		},
	},
	withoutRecommendedFriends = {
		type = "AddOmniRecommendations",
		recommendationsId = "recommendationsId",
		pageType = "Home",
		sortsExpirationTime = 2434324,
		recommendations = {
			Home = {
				omniSessionId = "omniSessionId1",
				sorts = {
					[1] = list[1],
					[2] = list[2],
				},
				metadata = {
					CatalogAsset = {},
					CatalogBundle = {},
					RecommendedFriend = {},
					Game = Game,
				},
			},
		},
	},
	invalidRecommendedFriendsSort = {
		type = "AddOmniRecommendations",
		recommendationsId = "recommendationsId",
		pageType = "Home",
		sortsExpirationTime = 2434324,
		recommendations = {
			Home = {
				omniSessionId = "omniSessionId1",
				sorts = {
					[1] = list[1],
					[2] = list[2],
					[3] = {
						topicId = "topicId3",
						treatmentType = "FriendRecommendationCarousel",
						topic = "",
						recommendations = nil,
					},
				},
				metadata = {
					CatalogAsset = {},
					CatalogBundle = {},
					RecommendedFriend = {},
					Game = Game,
				},
			},
		},
	},
	recommendedFriendMetadata = v,
	recommendedFriendSort = recommendedFriendSort,
}