local RoduxUsers = script:FindFirstAncestor("RoduxUsers")
local parent = RoduxUsers.Parent
local Rodux = require(parent.Rodux)
local Cryo = require(parent.Cryo)

local Actions = RoduxUsers.Actions
local Models = RoduxUsers.Models
local UserRemoved = require(Actions.UserRemoved)
local UserUpdated = require(Actions.UserUpdated)
local UserModel = require(Models.UserModel)

local v = {}

local function fn(p, list)
	local userModels = {}

	for _, item in ipairs(list) do
		local id = tostring(item.id)

		userModels[id] = UserModel.new({
			id = id,
			username = item.name or "",
			displayName = item.displayName or "",
			hasVerifiedBadge = item.hasVerifiedBadge,
			created = item.created,
		})
	end

	return Cryo.Dictionary.join(p, userModels)
end

return function(p)
	local usersNetworking = p.usersNetworking
	local friendsNetworking = p.friendsNetworking

	return Rodux.createReducer(v, {
		[usersNetworking.GetUserV2FromUserId.Succeeded.name] = function(p, p2)
			return fn(p, { p2.responseBody })
		end,

		[usersNetworking.GetSkinnyUsersFromUserIds.Succeeded.name] = function(p, p2)
			return fn(p, p2.responseBody.data)
		end,

		[friendsNetworking.GetFriendsFromUserId.Succeeded.name] = function(p, p2)
			return fn(p, p2.responseBody.data)
		end,

		[friendsNetworking.GetFriendRequests.Succeeded.name] = function(p, p2)
			return fn(p, p2.responseBody.data)
		end,

		[friendsNetworking.GetFriendRecommendationsFromUserId.Succeeded.name] = function(p, p2)
			return fn(p, p2.responseBody.data)
		end,

		[UserUpdated.name] = function(p, p2)
			assert(UserModel.isValid(p2.payload))

			return Cryo.Dictionary.join(p, { [p2.payload.id] = p2.payload })
		end,

		[UserRemoved.name] = function(p, p2)
			assert(type(p2.payload.id) == "string", "Expected id to be a string")

			return Cryo.Dictionary.join(p, { [p2.payload.id] = Cryo.None })
		end,
	})
end