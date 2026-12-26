local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent
local Rodux = require(parent2.Rodux)
local llama = require(parent2.llama)

local actions = parent.Actions
local FriendshipCreated = require(actions.FriendshipCreated)
local FriendshipDestroyed = require(actions.FriendshipDestroyed)
local FriendRequestCreated = require(actions.FriendRequestCreated)
local FriendRequestDeclined = require(actions.FriendRequestDeclined)

local roduxFriendsTypes = require(parent.roduxFriendsTypes)

local v = {}

local function mapFriendshipStatusToEnum(status: string) -- 3 equivalent calls inferred from this helper
	if status == "NotFriends" then
		return Enum.FriendStatus.NotFriend
	elseif status == "Friends" then
		return Enum.FriendStatus.Friend
	elseif status == "RequestSent" then
		return Enum.FriendStatus.FriendRequestSent
	elseif status == "RequestReceived" then
		return Enum.FriendStatus.FriendRequestReceived
	end
	return Enum.FriendStatus.Unknown
end

local function difference(items, items2)
	local set = {}
	for _, item in pairs(items) do
		set[item] = true
	end

	for _, item in pairs(items2) do
		set[item] = nil
	end

	local result = {}
	local i = 0
	for _, item in pairs(items) do
		if set[item] then
			i += 1
			result[i] = item
		end
	end

	return result
end

return function(p)
	local friendsNetworking = p.friendsNetworking
	return Rodux.createReducer(v, {
		[friendsNetworking.GetFriendshipStatus.Succeeded.name] = function(p, p2)
			local mappedFriendshipStatusesById = {}
			for _, v in pairs(p2.responseBody.data) do
				mappedFriendshipStatusesById[tostring(v.id)] = mapFriendshipStatusToEnum(v.status) -- inferred equivalent call
			end
			return llama.Dictionary.join(p, mappedFriendshipStatusesById)
		end,

		[friendsNetworking.GetFriendshipStatuses.Succeeded.name] = function(p, p2)
			local mappedFriendshipStatusesById = {}
			for _, v in pairs(p2.responseBody.data) do
				mappedFriendshipStatusesById[tostring(v.id)] = mapFriendshipStatusToEnum(v.status) -- inferred equivalent call
			end
			return llama.Dictionary.join(p, mappedFriendshipStatusesById)
		end,

		[friendsNetworking.GetExtendedFriendshipStatus.Succeeded.name] = function(p, p2)
			local id = tostring(p2.ids[1])
			return llama.Dictionary.join(p, { [id] = mapFriendshipStatusToEnum(p2.responseBody.status) }) -- inferred equivalent call
		end,

		[friendsNetworking.GetFriendsFromUserId.Succeeded.name] = function(p, p2)
			local keys = llama.Dictionary.keys(llama.Dictionary.filter(p, function(friendStatus)
				return friendStatus == Enum.FriendStatus.Friend
			end))
			local mapped = llama.List.map(llama.Dictionary.values(p2.responseBody.data), function(p)
				return tostring(p.id)
			end)
			local result = difference(mapped, keys)
			local result2 = difference(keys, mapped)
			for _, key in pairs(result) do
				p = llama.Dictionary.join(p, { [key] = Enum.FriendStatus.Friend })
			end
			for _, key in pairs(result2) do
				p = llama.Dictionary.join(p, { [key] = Enum.FriendStatus.Unknown })
			end

			return p
		end,

		[friendsNetworking.UnfriendTargetUserId.Succeeded.name] = function(p, p2)
			local users = tostring(p2.namedIds.users)
			return llama.Dictionary.join(p, { [users] = Enum.FriendStatus.NotFriend })
		end,

		[friendsNetworking.AcceptFriendRequestFromUserId.Succeeded.name] = function(p, p2)
			local id = tostring(p2.ids[1])
			return llama.Dictionary.join(p, { [id] = Enum.FriendStatus.Friend })
		end,

		[friendsNetworking.DeclineFriendRequestFromUserId.Succeeded.name] = function(p, p2)
			local ids = p2.ids
			local notFriends = {}
			for _, id in pairs(ids) do
				notFriends[tostring(id)] = Enum.FriendStatus.NotFriend
			end
			return llama.Dictionary.join(p, notFriends)
		end,

		[friendsNetworking.GetFriendRequests.Succeeded.name] = function(p, p2)
			local data = p2.responseBody.data
			local dict = {}
			for _, v in pairs(data) do
				dict[tostring(v.id)] = Enum.FriendStatus.FriendRequestReceived
			end
			return llama.Dictionary.join(p, dict)
		end,

		[friendsNetworking.DeclineAllFriendRequests.Succeeded.name] = function(items)
			local notFriends = {}
			for k, friendStatus in pairs(items) do
				if friendStatus == Enum.FriendStatus.FriendRequestReceived then
					notFriends[tostring(k)] = Enum.FriendStatus.NotFriend
				end
			end
			return llama.Dictionary.join(items, notFriends)
		end,

		[friendsNetworking.RequestFriendshipFromUserId.Succeeded.name] = function(p, p2)
			local users = tostring(p2.namedIds.users)
			return llama.Dictionary.join(p, { [users] = Enum.FriendStatus.FriendRequestSent })
		end,

		[friendsNetworking.RequestFriendshipFromContactId.Succeeded.name] = function(p, p2)
			local contacts = tostring(p2.namedIds.contacts)
			return llama.Dictionary.join(p, { [contacts] = Enum.FriendStatus.FriendRequestSent })
		end,

		[FriendshipDestroyed.name] = function(p, p2)
			local userId1 = tostring(p2.payload.userId1)
			return llama.Dictionary.join(p, { [userId1] = Enum.FriendStatus.NotFriend })
		end,

		[FriendshipCreated.name] = function(p, p2)
			local userId1 = tostring(p2.payload.userId1)
			return llama.Dictionary.join(p, { [userId1] = Enum.FriendStatus.Friend })
		end,

		[FriendRequestCreated.name] = function(p, p2)
			local requesteeId = tostring(p2.requesteeId)
			return llama.Dictionary.join(p, {
				[requesteeId] = Enum.FriendStatus.FriendRequestReceived,
			})
		end,

		[FriendRequestDeclined.name] = function(p, p2)
			local ids = p2.ids
			local notFriends = {}
			for _, id in pairs(ids) do
				notFriends[tostring(id)] = Enum.FriendStatus.NotFriend
			end
			return llama.Dictionary.join(p, notFriends)
		end,
	})
end