local FriendsRodux = script:FindFirstAncestor("FriendsRodux")
local parent = FriendsRodux.Parent
local Rodux = require(parent.Rodux)
local llama = require(parent.llama)

local Actions = FriendsRodux.Actions
local FriendshipCreated = require(Actions.FriendshipCreated)
local FriendshipDestroyed = require(Actions.FriendshipDestroyed)

local roduxFriendsTypes = require(FriendsRodux.roduxFriendsTypes)

local addUser = require(script.Parent.utils.addUser)
local removeUser = require(script.Parent.utils.removeUser)
local setFriendshipsInStore = require(script.Parent.utils.setFriendshipsInStore)
local removeTargetUserFriendshipInStore = require(script.Parent.utils.removeTargetUserFriendshipInStore)

local v = {}

return function(p)
	local friendsNetworking = p.friendsNetworking

	return Rodux.createReducer(v, {
		[FriendshipCreated.name] = function(dict, p)
			assert(type(p.payload.userId1) == "string", "Expected userId1 to be a string")
			assert(type(p.payload.userId2) == "string", "Expected userId2 to be a string")

			return llama.Dictionary.join(dict, {
				[p.payload.userId1] = addUser(dict[p.payload.userId1], p.payload.userId2),
				[p.payload.userId2] = addUser(dict[p.payload.userId2], p.payload.userId1),
			})
		end,

		[FriendshipDestroyed.name] = function(dict, p)
			assert(type(p.payload.userId1) == "string", "Expected userId1 to be a string")
			assert(type(p.payload.userId2) == "string", "Expected userId2 to be a string")

			return llama.Dictionary.join(dict, {
				[p.payload.userId1] = removeUser(dict[p.payload.userId1], p.payload.userId2),
				[p.payload.userId2] = removeUser(dict[p.payload.userId2], p.payload.userId1),
			})
		end,

		[friendsNetworking.GetFriendsFromUserId.Succeeded.name] = function(a, b)
			return setFriendshipsInStore(a, b)
		end,

		[friendsNetworking.UnfriendTargetUserId.Succeeded.name] = function(a, b)
			return removeTargetUserFriendshipInStore(a, b)
		end,
		[friendsNetworking.AcceptFriendRequestFromUserId.Succeeded.name] = function(dict, p)
			local id = tostring(p.ids[1])
			local currentUserId = tostring(p.additionalData.currentUserId)

			return llama.Dictionary.join(dict, {
				[id] = addUser(dict[id], currentUserId),
				[currentUserId] = addUser(dict[currentUserId], id),
			})
		end,
	})
end