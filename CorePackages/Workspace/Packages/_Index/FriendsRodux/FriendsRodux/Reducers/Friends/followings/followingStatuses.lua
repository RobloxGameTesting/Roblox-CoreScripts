local FriendsRodux = script:FindFirstAncestor("FriendsRodux")
local parent = FriendsRodux.Parent
local roduxFriendsTypes = require(FriendsRodux.roduxFriendsTypes)

local Rodux = require(parent.Rodux)
local Dash = require(parent.Dash)

local v = {}
return function(p)
	local friendsNetworking = p.friendsNetworking
	local userBlockingNetworking = p.userBlockingNetworking

	return Rodux.createReducer(v, {
		[friendsNetworking.GetFollowingExists.Succeeded.name] = function(p, p2)
			local dict = {}
			Dash.forEach(p2.responseBody.followings, function(following)
				dict[tostring(following.userId)] = {
					isFollowed = following.isFollowed,
					isFollowing = following.isFollowing,
				}
			end)
			return Dash.join(p, dict)
		end,

		[userBlockingNetworking.BlockUserById.Succeeded.name] = function(p, p2)
			local users = tostring(p2.namedIds.users)
			return Dash.join(p, {
				[users] = { isFollowed = false, isFollowing = false },
			})
		end,
	})
end