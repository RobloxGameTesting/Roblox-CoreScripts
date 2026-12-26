local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent
local React = require(parent.React)
local Cryo = require(parent.Cryo)
local DataHydration = require(parent.DataHydration)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local FriendsRecommendations = require(parent.DataHydration.FriendsRecommendations)
local FriendsRecommendationsStore = FriendsRecommendations.FriendsRecommendationsStore
local DataSource = FriendsRecommendations.Enums.DataSource

local friendsStore = DataHydration.Friends.FriendsStore.get()
local v = { skipFetch = true }

return function(_: string)
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local friendsRecommendations = FriendsRecommendationsStore.get().getFriendsRecommendations(
				DataSource.HomepageFriendsCarousel,
				v
			)
			local data = friendsRecommendations.data(p)
			local data2 = data and data.data or {}

			return Cryo.List.map(data2, function(data)
				local id = data.id
				local friendshipStatus = friendsStore.GetFriendshipStatus(id, v)

				local friendStatus = if friendshipStatus then friendshipStatus.data(p) else nil

				return {
					id = id,
					mutualFriendsCount = data.contextProps.mutualFriendsCount,
					contextType = data.contextProps.contextType,
					rank = data.rank,
					hasIncomingFriendRequest = data.hasIncomingFriendRequest,
					isFriendWithUser = if friendStatus then friendStatus == Enum.FriendStatus.Friend else false,

					hasPendingFriendRequest =
						if friendStatus then friendStatus == Enum.FriendStatus.FriendRequestSent else false,

					canSendFriendRequest = not friendStatus or friendStatus == Enum.FriendStatus.NotFriend,
				}
			end)
		end)
	end, {})

	return SignalsReact.useSignalState(computed) or {}
end