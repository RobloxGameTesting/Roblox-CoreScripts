local RoduxUsers = script:FindFirstAncestor("RoduxUsers")
local parent = RoduxUsers.Parent
local Rodux = require(parent.Rodux)
local Cryo = require(parent.Cryo)

local Actions = RoduxUsers.Actions
local Models = RoduxUsers.Models

local UserRemoved = require(Actions.UserRemoved)
local UserUpdated = require(Actions.UserUpdated)
local UserModel = require(Models.UserModel)

local function fn(id, items) -- 1 equivalent call inferred from this helper
	local foundKey
	for k, item in pairs(items) do
		if item == id then
			foundKey = k
			break
		end
	end

	return foundKey
end

local function fn2(p, list)
	local byName = {}
	for _, item in ipairs(list) do
		if item.name then
			byName[item.name] = tostring(item.id)
		end
	end

	return Cryo.Dictionary.join(p, byName)
end

local v = {}
return function(p)
	local usersNetworking = p.usersNetworking
	local friendsNetworking = p.friendsNetworking

	return Rodux.createReducer(v, {
		[usersNetworking.GetUserV2FromUserId.Succeeded.name] = function(p, p2)
			return fn2(p, { p2.responseBody })
		end,

		[usersNetworking.GetSkinnyUsersFromUserIds.Succeeded.name] = function(p, p2)
			return fn2(p, p2.responseBody.data)
		end,

		[friendsNetworking.GetFriendsFromUserId.Succeeded.name] = function(p, p2)
			return fn2(p, p2.responseBody.data)
		end,

		[friendsNetworking.GetFriendRequests.Succeeded.name] = function(p, p2)
			return fn2(p, p2.responseBody.data)
		end,

		[friendsNetworking.GetFriendRecommendationsFromUserId.Succeeded.name] = function(p, p2)
			return fn2(p, p2.responseBody.data)
		end,

		[UserUpdated.name] = function(p, p2)
			assert(UserModel.isValid(p2.payload))

			return Cryo.Dictionary.join(p, { [p2.payload.username] = p2.payload.id })
		end,

		[UserRemoved.name] = function(items, p)
			assert(type(p.payload.id) == "string", "Expected id to be a string")

			local found = fn(p.payload.id, items) -- inferred equivalent call

			if found then
				return Cryo.Dictionary.join(items, { [found] = Cryo.None })
			end

			return items
		end,
	})
end