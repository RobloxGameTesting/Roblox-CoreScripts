local parent = script.Parent.Parent.Parent.Parent
local parent2 = parent.Parent
local Rodux = require(parent2.Rodux)

local actions = parent.Actions
local FriendRequestCreated = require(actions.FriendRequestCreated)

local roduxFriendsTypes = require(parent.roduxFriendsTypes)

local llama = require(parent2.llama)

local v = {}

return function(p)
	local friendsNetworking = p.friendsNetworking

	return Rodux.createReducer(v, {
		[friendsNetworking.GetFriendRequests.Succeeded.name] = function(p, p2)
			local responseBody = p2.responseBody
			local data = responseBody.data

			local dict = {}
			for _, v in pairs(data) do
				dict[tostring(v.id)] = v.isUnseen
			end
			local joined = llama.Dictionary.join(p, dict)

			return joined
		end,
		[FriendRequestCreated.name] = function(p, p2)
			local requesteeId = p2.requesteeId

			return llama.Dictionary.join(p, { [tostring(requesteeId)] = true })
		end,
		[friendsNetworking.ClearNewFriendRequests.Succeeded.name] = function(_, _)
			return v
		end,
	})
end