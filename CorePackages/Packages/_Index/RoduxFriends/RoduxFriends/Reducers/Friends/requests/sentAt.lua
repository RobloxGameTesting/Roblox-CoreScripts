local Package = script.Parent.Parent.Parent.Parent
local parent = Package.Parent
local Rodux = require(parent.Rodux)

local roduxFriendsTypes = require(Package.roduxFriendsTypes)

local Actions = Package.Actions
local FriendRequestCreated = require(Actions.FriendRequestCreated)
local FriendRequestDeclined = require(Actions.FriendRequestDeclined)
local FriendshipCreated = require(Actions.FriendshipCreated)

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

			local dateTimesById = {}
			for _, v in pairs(data) do
				dateTimesById[tostring(v.id)] = DateTime.fromIsoDate(v.friendRequest.sentAt)
			end

			return llama.Dictionary.join(p, dateTimesById)
		end,
		[FriendRequestCreated.name] = function(p, p2)
			local requesteeId = tostring(p2.requesteeId)
			local sentAt = p2.sentAt

			return llama.Dictionary.join(p, { [requesteeId] = DateTime.fromIsoDate(sentAt) })
		end,
		[FriendRequestDeclined.name] = function(p, p2)
			local ids = p2.ids

			return removeIdsFromRequestsStore(p, ids)
		end,
		[FriendshipCreated.name] = function(p, p2)
			return removeIdsFromRequestsStore(p, { p2.payload.userId1, p2.payload.userId2 })
		end,
		[friendsNetworking.DeclineAllFriendRequests.Succeeded.name] = function()
			return v
		end,
	})
end