local FriendsRecommendationsStoreTypes = require(script.FriendsRecommendationsStoreTypes)
local SduiFriendRecommendationTypes = require(script.SduiFriendRecommendationTypes)
local createSduiFriendRecommendationsStore = require(script.createSduiFriendRecommendationsStore)

return {
	FriendsRecommendationsStore = require(script.FriendsRecommendationsStore),
	Enums = require(script.Enums),
	FriendRecommendations = require(script.SduiFriendRecommendations),
}