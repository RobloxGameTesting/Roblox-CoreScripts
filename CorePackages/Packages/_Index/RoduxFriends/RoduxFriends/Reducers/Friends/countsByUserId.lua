local RoduxFriends = script:FindFirstAncestor("RoduxFriends")
local parent = RoduxFriends.Parent
local llama = require(parent.llama)

local Actions = RoduxFriends.Actions
local FriendshipCreated = require(Actions.FriendshipCreated)
local FriendshipDestroyed = require(Actions.FriendshipDestroyed)
local addUser = require(script.Parent.utils.addUser)
local removeUser = require(script.Parent.utils.removeUser)
local setFriendshipsInStore = require(script.Parent.utils.setFriendshipsInStore)
local removeTargetUserFriendshipInStore = require(script.Parent.utils.removeTargetUserFriendshipInStore)
local countUserFriendsInStore = require(script.Parent.utils.countUserFriendsInStore)

local v = {
	byUserId = {},
	countsByUserId = {},
}

return function(p)
	local friendsNetworking = p.friendsNetworking

	return function(p, p2)
		local v2 = p or v

		if p2 and p2.type == FriendshipCreated.name then
			assert(type(p2.payload.userId1) == "string", "Expected userId1 to be a string")
			assert(type(p2.payload.userId2) == "string", "Expected userId2 to be a string")

			return llama.Dictionary.join(v2.countsByUserId, {
				[p2.payload.userId1] = #addUser(v2.byUserId[p2.payload.userId1], p2.payload.userId2),
				[p2.payload.userId2] = #addUser(v2.byUserId[p2.payload.userId2], p2.payload.userId1),
			})
		end

		if p2 and p2.type == FriendshipDestroyed.name then
			assert(type(p2.payload.userId1) == "string", "Expected userId1 to be a string")
			assert(type(p2.payload.userId2) == "string", "Expected userId2 to be a string")

			return llama.Dictionary.join(v2.countsByUserId, {
				[p2.payload.userId1] = #removeUser(v2.byUserId[p2.payload.userId1], p2.payload.userId2),
				[p2.payload.userId2] = #removeUser(v2.byUserId[p2.payload.userId2], p2.payload.userId1),
			})
		end

		if p2 and p2.type == friendsNetworking.GetFriendsFromUserId.Succeeded.name then
			local result = setFriendshipsInStore(v2.byUserId, p2)
			return countUserFriendsInStore(result)
		end

		if p2 and p2.type == friendsNetworking.UnfriendTargetUserId.Succeeded.name then
			local result = removeTargetUserFriendshipInStore(p.byUserId, p2)
			return countUserFriendsInStore(result)
		end

		return v2.countsByUserId
	end
end