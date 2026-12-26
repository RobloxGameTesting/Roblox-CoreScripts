local parent = script.Parent.Parent.Parent
local dependencies = require(parent.dependencies)
local parent2 = parent.Parent

local React = dependencies.React
local Localization = require(parent2.Localization)
local useLocalization = Localization.Hooks.useLocalization
local SocialCommon = require(parent2.SocialCommon)
local getRecommendationContextualInfoDisplay = SocialCommon.Utils.getRecommendationContextualInfoDisplay
local FFlagShowClassmatesOnPYMK = require(parent2.SharedFlags.FFlagShowClassmatesOnPYMK)
local FFlagProfilePlatformSeededPymk = require(parent2.SharedFlags).FFlagProfilePlatformSeededPymk

local UserList = require(parent2.UserList)

local function useContextualInfo(data)
	local localized = useLocalization({
		singularMutualConnection = "Feature.Friends.Label.OneMutual",
		mutualConnections = {
			"Feature.Friends.Label.MultipleMutuals",
			numConnections = data.recommendation.mutualFriendsCount,
		},
		frequents = "Feature.Friends.Label.Frequent",
		connectionRequests = "Feature.Friends.Label.Request",
		contacts = "Feature.Friends.Description.FromContacts",
		classmates = FFlagShowClassmatesOnPYMK and "Feature.Schools.Label.Classmates" or nil,
		friendOfSeed = if FFlagProfilePlatformSeededPymk and data.seedUserDisplayName
			then { "Feature.Friends.Label.FriendOfUser", displayName = data.seedUserDisplayName }
			else nil,
	})

	return React.useMemo(function()
		return getRecommendationContextualInfoDisplay({
			recommendation = {
				contextType = data.recommendation.contextType,
				mutualFriendsList = data.recommendation.mutualFriendsList,
				mutualFriendsCount = data.recommendation.mutualFriendsCount,
				hasIncomingFriendRequest = data.hasIncomingFriendRequest,
			},

			localized = localized,
		})
	end, {
		localized,
		data.recommendation.contextType,
		data.recommendation.mutualFriendsList,
		data.recommendation.mutualFriendsCount,
		data.hasIncomingFriendRequest,
	})
end

return useContextualInfo