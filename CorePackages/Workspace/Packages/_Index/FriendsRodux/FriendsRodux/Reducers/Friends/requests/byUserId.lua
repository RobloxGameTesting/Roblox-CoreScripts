local Package = script.Parent.Parent.Parent.Parent
local parent = Package.Parent
local Rodux = require(parent.Rodux)

local Actions = Package.Actions
local FriendRequestCreated = require(Actions.FriendRequestCreated)
local FriendRequestDeclined = require(Actions.FriendRequestDeclined)
local FriendshipCreated = require(Actions.FriendshipCreated)

local removeIdsFromRequestsStore = require(Package.Reducers.Friends.utils.removeIdsFromRequestsStore)
local roduxFriendsTypes = require(Package.roduxFriendsTypes)

local llama = require(parent.llama)

local v = {}

return function(p)
	local friendsNetworking = p.friendsNetworking
	local networkingBlocking = p.networkingBlocking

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

			local idSet = {}
			for _, v in pairs(data) do
				idSet[tostring(v.id)] = true
			end
			local joined = llama.Dictionary.join(p, idSet)

			return joined
		end,
		[FriendRequestCreated.name] = function(p, p2)
			local requesteeId = p2.requesteeId

			return llama.Dictionary.join(p, { [tostring(requesteeId)] = true })
		end,
		[FriendRequestDeclined.name] = function(p, p2)
			local ids = p2.ids

			return removeIdsFromRequestsStore(p, ids)
		end,
		[FriendshipCreated.name] = function(p, p2)
			assert(type(p2.payload.userId1) == "string", "Expected userId1 to be a string")
			assert(type(p2.payload.userId2) == "string", "Expected userId2 to be a string")

			return removeIdsFromRequestsStore(p, { p2.payload.userId1, p2.payload.userId2 })
		end,
		[friendsNetworking.DeclineAllFriendRequests.Succeeded.name] = function()
			return {}
		end,

		[networkingBlocking.BlockUserById.Succeeded.name] = function(p, p2)
			local users = tostring(p2.namedIds.users)
			local list = { users }

			return removeIdsFromRequestsStore(p, list)
		end,
	})
end