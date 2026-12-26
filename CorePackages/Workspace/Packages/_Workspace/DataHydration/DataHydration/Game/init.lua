local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local createGameInfoStore = require(script.GameInfo.createGameInfoStore)
local createFavoritesStore = require(script.Favorites.createFavoritesStore)
local createFollowingsStore = require(script.Followings.createFollowingsStore)
local createVotesStore = require(script.Votes.createVotesStore)
local createUserVoteFeedbackMetadataStore = require(script.Votes.createUserVoteFeedbackMetadataStore)
local createPlayabilityStore = require(script.Playability.createPlayabilityStore)
local createAgeRecommendationStore = require(script.AgeRecommendations.createAgeRecommendationStore)
local createGameMediaStore = require(script.GameMedia.createGameMediaStore)
local createGameIconStore = require(script.GameIcon.createGameIconStore)
local GameIconSize = require(script.GameIcon.GameIconSize)

local getFavoritesStore = require(script.Favorites.getFavoritesStore)
local getGameInfoStore = require(script.GameInfo.getGameInfoStore)
local getGameIconStore = require(script.GameIcon.getGameIconStore)
local getFollowingsStore = require(script.Followings.getFollowingsStore)
local getVotesStore = require(script.Votes.getVotesStore)
local getUserVoteFeedbackMetadataStore = require(script.Votes.getUserVoteFeedbackMetadataStore)

local getAgeRecommendationStore = require(script.AgeRecommendations.getAgeRecommendationStore)
local getPlayabilityStore = require(script.Playability.getPlayabilityStore)
local getGameMediaStore = require(script.GameMedia.getGameMediaStore)
local getConnectionsPlayedStore = require(script.ConnectionsPlayed.getConnectionsPlayedStore)
local createConnectionsPlayedStore = require(script.ConnectionsPlayed.createConnectionsPlayedStore)

local GamePass = require(script.GamePass)
local createGamePassStore = GamePass.createGamePassStore
local getGamePassStore = GamePass.getGamePassStore

local GameDeveloperProduct = require(script.GameDeveloperProduct)
local createGameDeveloperProductStore = GameDeveloperProduct.createGameDeveloperProductStore
local getGameDeveloperProductStore = GameDeveloperProduct.getGameDeveloperProductStore

local GameSubscription = require(script.GameSubscription)
local createGameSubscriptionStore = GameSubscription.createGameSubscriptionStore
local getGameSubscriptionStore = GameSubscription.getGameSubscriptionStore

local FollowingsStoreTypes = require(script.Followings.FollowingsStoreTypes)
local VotesStoreTypes = require(script.Votes.VotesStoreTypes)
local VotesUtils = require(script.Votes.VotesUtils)
local FavoritesStoreTypes = require(script.Favorites.FavoritesStoreTypes)
local AgeRecommendationStoreTypes = require(script.AgeRecommendations.AgeRecommendationStoreTypes)
local AgeRecommendationUtils = require(script.AgeRecommendations.AgeRecommendationUtils)
local GameInfoStoreTypes = require(script.GameInfo.GameInfoStoreTypes)
local GameIconStoreTypes = require(script.GameIcon.GameIconStoreTypes)
local PlayabilityStoreTypes = require(script.Playability.PlayabilityStoreTypes)
local GameMediaStoreTypes = require(script.GameMedia.GameMediaStoreTypes)
local UserVoteFeedbackMetadataStoreTypes = require(script.Votes.UserVoteFeedbackMetadataStoreTypes)
local GamePassStoreTypes = require(script.GamePass.GamePassStoreTypes)
local GameDeveloperProductStoreTypes = require(script.GameDeveloperProduct.GameDeveloperProductStoreTypes)
local GameSubscriptionStoreTypes = require(script.GameSubscription.GameSubscriptionStoreTypes)
local GamePassVoteStoreTypes = require(script.GamePassVote.GamePassVoteStoreTypes)

local FFlagLuaAppDataHydrationConnectionsPlayedStore = require(parent.SharedFlags).FFlagLuaAppDataHydrationConnectionsPlayedStore
local FFlagSduiToggleGamePassVote = require(parent.SharedFlags).FFlagSduiToggleGamePassVote

return {
	createGamePassStore = createGamePassStore,
	getGamePassStore = getGamePassStore,
	createGamePassVoteStore =
		if FFlagSduiToggleGamePassVote then require(script.GamePassVote.createGamePassVoteStore) else nil,

	getGamePassVoteStore =
		if FFlagSduiToggleGamePassVote then require(script.GamePassVote.getGamePassVoteStore) else nil,

	createGameDeveloperProductStore = createGameDeveloperProductStore,
	getGameDeveloperProductStore = getGameDeveloperProductStore,
	createGameSubscriptionStore = createGameSubscriptionStore,
	getGameSubscriptionStore = getGameSubscriptionStore,
	createFavoritesStore = createFavoritesStore,
	createAgeRecommendationStore = createAgeRecommendationStore,
	createFollowingsStore = createFollowingsStore,
	createGameInfoStore = createGameInfoStore,
	createPlayabilityStore = createPlayabilityStore,
	createVotesStore = createVotesStore,
	createUserVoteFeedbackMetadataStore = createUserVoteFeedbackMetadataStore,
	createConnectionsPlayedStore =
		if FFlagLuaAppDataHydrationConnectionsPlayedStore then createConnectionsPlayedStore else nil,

	getFavoritesStore = getFavoritesStore,
	getAgeRecommendationStore = getAgeRecommendationStore,
	getFollowingsStore = getFollowingsStore,
	getGameInfoStore = getGameInfoStore,
	getPlayabilityStore = getPlayabilityStore,
	getVotesStore = getVotesStore,
	getUserVoteFeedbackMetadataStore = getUserVoteFeedbackMetadataStore,
	VotesUtils = VotesUtils,
	AgeRecommendationUtils = AgeRecommendationUtils,
	getConnectionsPlayedStore =
		if FFlagLuaAppDataHydrationConnectionsPlayedStore then getConnectionsPlayedStore else nil,

	createGameMediaStore = createGameMediaStore,
	getGameMediaStore = getGameMediaStore,
	createGameIconStore = createGameIconStore,
	getGameIconStore = getGameIconStore,
	GameIconSize = GameIconSize,
}