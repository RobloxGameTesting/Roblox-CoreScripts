local parent = script.Parent.Parent.Parent.Parent
local parent2 = parent.Parent
local Rodux = require(parent2.Rodux)

local roduxFriendsTypes = require(parent.roduxFriendsTypes)
local actions = parent.Actions
local ClearNewFriendRequestsCountUpdated = require(actions.ClearNewFriendRequestsCountUpdated)

return function(p)
	local friendsNetworking = p.friendsNetworking
	return Rodux.createReducer(0, {
		[ClearNewFriendRequestsCountUpdated.name] = function(_, _): number
			return 0
		end,
		[friendsNetworking.GetNewFriendRequestsCount.Succeeded.name] = function(_, p)
			return p.responseBody.count
		end,
		[friendsNetworking.ClearNewFriendRequests.Succeeded.name] = function(_, _): number
			return 0
		end,
	})
end