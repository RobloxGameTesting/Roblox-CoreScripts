local parent = script.Parent.Parent.Parent.Parent
local parent2 = parent.Parent
local Rodux = require(parent2.Rodux)
local llama = require(parent2.llama)

local actions = parent.Actions
local RecommendationCreated = require(actions.RecommendationCreated)
local FriendRequestDeclined = require(actions.FriendRequestDeclined)

local roduxFriendsTypes = require(parent.roduxFriendsTypes)

local v = {}

return function(p)
	local friendsNetworking = p.friendsNetworking

	return Rodux.createReducer(v, {
		[RecommendationCreated.name] = function(p, p2)
			local recommendedUser = p2.payload.recommendedUser
			local id = tostring(recommendedUser.id)
			local v = if recommendedUser.hasIncomingFriendRequest then true else false

			return llama.Dictionary.join(p, { [id] = v })
		end,
		[friendsNetworking.GetFriendRecommendationsFromUserId.Succeeded.name] = function(p, p2)
			local filtered = llama.List.filter(p2.responseBody.data, function(p)
				return p.contextType ~= "Contacts"
			end, {})

			local reduced = llama.List.reduce(filtered, function(byId, value)
				local id = tostring(value.id)
				byId[id] = if value.friendRequest then true else false
				return byId
			end, {})

			return llama.Dictionary.join(p, reduced)
		end,

		[friendsNetworking.DeclineFriendRequestFromUserId.Succeeded.name] = function(p, p2)
			local ids = p2.ids
			local reduced = llama.List.reduce(ids, function(dict, value)
				dict[tostring(value)] = false
				return dict
			end, {})

			return llama.Dictionary.join(p, reduced)
		end,

		[FriendRequestDeclined.name] = function(p, p2)
			local ids = p2.ids
			local reduced = llama.List.reduce(ids, function(dict, value)
				dict[tostring(value)] = false
				return dict
			end, {})

			return llama.Dictionary.join(p, reduced)
		end,

		[friendsNetworking.DeclineAllFriendRequests.Succeeded.name] = function(_)
			return v
		end,
	})
end