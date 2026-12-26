local parent = script.Parent.Parent.Parent.Parent
local parent2 = parent.Parent
local Rodux = require(parent2.Rodux)
local llama = require(parent2.llama)

local models = parent.Models
local Recommendation = require(models.Recommendation)
local actions = parent.Actions
local RecommendationCreated = require(actions.RecommendationCreated)
local FriendshipCreated = require(actions.FriendshipCreated)
local RecommendationDestroyed = require(actions.RecommendationDestroyed)

local roduxFriendsTypes = require(parent.roduxFriendsTypes)

local v = {}

local function fn(p, byBaseUserId) -- 3 equivalent calls inferred from this helper
	local entry = byBaseUserId[p.baseUserId]

	return if entry then llama.Dictionary.removeKey(entry, p.recommendedUserId) else nil
end

local function fn2(p, p2)
	return llama.Dictionary.join(p2, {
		[p.userId1] = fn({ baseUserId = p.userId1, recommendedUserId = p.userId2 }, p2), -- inferred equivalent call

		[p.userId2] = fn({ baseUserId = p.userId2, recommendedUserId = p.userId1 }, p2), -- inferred equivalent call
	})
end

local function fn3(p, p2) -- 1 equivalent call inferred from this helper
	local v = p2

	llama.Dictionary.map(p.users, function(user)
		v = fn2({
			userId1 = p.baseFriendId,
			userId2 = tostring(user.id),
		}, v)
	end)

	return v
end

return function(p)
	local friendsNetworking = p.friendsNetworking
	local networkingBlocking = p.networkingBlocking

	return Rodux.createReducer(v, {
		[RecommendationCreated.name] = function(byBaseUserId, p)
			local baseUserId = tostring(p.payload.baseUserId)
			local id = tostring(p.payload.recommendedUser.id)

			local v = byBaseUserId[baseUserId] or {}

			return llama.Dictionary.join(byBaseUserId, {
				[baseUserId] = llama.Dictionary.join(v, { [id] = Recommendation.format(p.payload.recommendedUser) }),
			})
		end,

		[RecommendationDestroyed.name] = function(p, p2)
			return llama.Dictionary.join(p, { [p2.payload.baseUserId] = fn(p2.payload, p) }) -- inferred equivalent call
		end,

		[friendsNetworking.GetFriendRecommendationsFromUserId.Succeeded.name] = function(byUsers, p)
			local users = tostring(p.namedIds.users)
			local data = p.responseBody.data

			local mapped = llama.Dictionary.map(data, function(data, _)
				local id = if data.contextType == "Contacts" then data.contactId else tostring(data.id)

				return Recommendation.format({
					id = id,
					contactId = data.contactId,
					mutualFriendsList = data.mutualFriendsList,
					rank = data.rank,
					contextType = data.contextType,
					thumbnailEntities = data.thumbnailEntities,
					displayName = data.displayName,
				}), id
			end)

			local byUser = byUsers[users] or {}

			return llama.Dictionary.join(byUsers, {
				[users] = llama.Dictionary.join(byUser, mapped),
			})
		end,

		[FriendshipCreated.name] = function(p, p2)
			return fn2(p2.payload, p)
		end,

		[friendsNetworking.GetFriendsFromUserId.Succeeded.name] = function(p, p2)
			return fn3({ baseFriendId = tostring(p2.namedIds.users), users = p2.responseBody.data }, p) -- inferred equivalent call
		end,

		[friendsNetworking.AcceptFriendRequestFromUserId.Succeeded.name] = function(p, p2)
			local userId2 = tostring(p2.ids[1])
			local currentUserId = tostring(p2.additionalData.currentUserId)

			return fn2({
				userId1 = currentUserId,
				userId2 = userId2,
			}, p)
		end,

		[networkingBlocking.BlockUserById.Succeeded.name] = function(p, p2)
			local currentUserId = tostring(p2.additionalData.currentUserId)
			local users = tostring(p2.namedIds.users)

			return fn2({
				userId1 = currentUserId,
				userId2 = users,
			}, p)
		end,
	})
end