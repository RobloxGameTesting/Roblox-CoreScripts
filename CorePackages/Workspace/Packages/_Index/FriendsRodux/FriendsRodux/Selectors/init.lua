return function(p)
	return {
		isFriendsWith = require(script.isFriendsWith)(p),
		getSortedByRankRecommendations = require(script.getSortedByRankRecommendations)(p),
		selectFriendshipStatusesByUserIds = require(script.selectFriendshipStatusesByUserIds)(p),
		getRecommendationIdsBySource = require(script.getRecommendationIdsBySource)(p),
		selectRecommendationsForUserId = require(script.selectRecommendationsForUserId)(p),
		getSortedByRankRecommendationIds = require(script.getSortedByRankRecommendationIds)(p),
	}
end