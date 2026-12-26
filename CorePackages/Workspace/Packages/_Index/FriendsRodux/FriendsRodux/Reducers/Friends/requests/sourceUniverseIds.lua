local Package = script.Parent.Parent.Parent.Parent
local parent = Package.Parent
local Rodux = require(parent.Rodux)

local Actions = Package.Actions
local FriendRequestCreated = require(Actions.FriendRequestCreated)
local FriendRequestDeclined = require(Actions.FriendRequestDeclined)

local roduxFriendsTypes = require(Package.roduxFriendsTypes)
local removeIdsFromRequestsStore = require(Package.Reducers.Friends.utils.removeIdsFromRequestsStore)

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

			local sourceUniverseIdsById = {}
			for _, v in pairs(data) do
				sourceUniverseIdsById[tostring(v.id)] = v.friendRequest.sourceUniverseId
			end
			local joined = llama.Dictionary.join(p, sourceUniverseIdsById)

			return joined
		end,
		[FriendRequestCreated.name] = function(p, p2)
			local requesteeId = p2.requesteeId
			local sourceUniverseId = p2.sourceUniverseId

			return llama.Dictionary.join(p, { [tostring(requesteeId)] = sourceUniverseId })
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