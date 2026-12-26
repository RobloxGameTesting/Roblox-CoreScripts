local FriendsRodux = script:FindFirstAncestor("FriendsRodux")
local parent = FriendsRodux.Parent
local Rodux = require(parent.Rodux)
local Actions = FriendsRodux.Actions
local roduxFriendsTypes = require(FriendsRodux.roduxFriendsTypes)
local RequestReceivedCountUpdated = require(Actions.RequestReceivedCountUpdated)

return function(p)
	local friendsNetworking = p.friendsNetworking

	return Rodux.createReducer(0, {
		[RequestReceivedCountUpdated.name] = function(_, p)
			assert(type(p.payload.count) == "number", "Expected count to be a number")

			return p.payload.count
		end,

		[friendsNetworking.GetFriendRequestsCount.Succeeded.name] = function(_, p)
			return p.responseBody.count
		end,
	})
end