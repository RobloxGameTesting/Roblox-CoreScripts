local FriendsRodux = script:FindFirstAncestor("FriendsRodux")
local parent = FriendsRodux.Parent
local Rodux = require(parent.Rodux)
local Cryo = require(parent.Cryo)
local roduxFriendsTypes = require(FriendsRodux.roduxFriendsTypes)
local v = {}

return function(p)
	local friendsNetworking = p.friendsNetworking

	return Rodux.createReducer(v, {
		[friendsNetworking.GetFriendsCountFromUserId.Succeeded.name] = function(p, p2)
			local users = tostring(p2.namedIds.users)
			return Cryo.Dictionary.union(p, { [users] = p2.responseBody.count })
		end,
	})
end