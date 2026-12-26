local Package = script.Parent.Parent.Parent.Parent
local parent = Package.Parent
local Rodux = require(parent.Rodux)

local Actions = Package.Actions
local FriendRequestCreated = require(Actions.FriendRequestCreated)
local FriendRequestDeclined = require(Actions.FriendRequestDeclined)

local removeIdsFromRequestsStore = require(Package.Reducers.Friends.utils.removeIdsFromRequestsStore)
local roduxFriendsTypes = require(Package.roduxFriendsTypes)

local llama = require(parent.llama)

local v = {}

return function(p)
	local friendsNetworking = p.friendsNetworking

	return Rodux.createReducer(v, {
		[friendsNetworking.AcceptFriendRequestFromUserId.Succeeded.name] = function(p, p2)
			local ids = p2.ids

			return removeIdsFromRequestsStore(p, ids)
		end,
		[friendsNetworking.DeclineFriendRequestFromUserId.Succeeded.name] = function(p, p2)
			local ids = p2.ids

			return removeIdsFromRequestsStore(p, ids)
		end,
		[friendsNetworking.GetFriendRequests.Succeeded.name] = function(p, p2)
			local responseBody = p2.responseBody
			local data = responseBody.data

			local values = {}
			for _, v in pairs(data) do
				if v.mutualFriendsList then
					values[tostring(v.id)] = llama.List.map(v.mutualFriendsList, function(mutualFriend)
						return tostring(mutualFriend)
					end)
				end
			end
			local joined = llama.Dictionary.join(p, values)

			return joined
		end,
		[FriendRequestCreated.name] = function(p, p2)
			local requesteeId = p2.requesteeId
			local mutualFriends = p2.mutualFriends

			return llama.Dictionary.join(p, {
				[tostring(requesteeId)] = llama.List.map(mutualFriends, function(mutualFriend)
					return tostring(mutualFriend)
				end),
			})
		end,
		[FriendRequestDeclined.name] = function(p, p2)
			local ids = p2.ids

			return removeIdsFromRequestsStore(p, ids)
		end,
		[friendsNetworking.DeclineAllFriendRequests.Succeeded.name] = function()
			return {}
		end,
	})
end