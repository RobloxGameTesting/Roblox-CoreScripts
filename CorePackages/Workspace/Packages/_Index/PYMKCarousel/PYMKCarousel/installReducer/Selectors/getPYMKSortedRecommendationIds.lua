local parent = script.Parent.Parent.Parent
local dependencies = require(parent.dependencies)

local RoduxFriends = dependencies.RoduxFriends
local llama = dependencies.llama
local RecommendationContextType = RoduxFriends.Enums.RecommendationContextType

local filterOutPYMKRecommendations = require(script.Parent.filterOutPYMKRecommendations)

local function getPYMKSortedRecommendationIds(p: string)
	return function(p2)
		local result = filterOutPYMKRecommendations(RoduxFriends.Selectors.getSortedByRankRecommendations(p2, p))(p2)

		return llama.List.map(result, function(data, absolutePosition)
			return {
				id = data.id,
				absolutePosition = absolutePosition,
				recommendationRank = data.rank,
				recommendationContextType = data.contextType,
				hasIncomingFriendRequest = nil,
			}
		end)
	end
end

return getPYMKSortedRecommendationIds