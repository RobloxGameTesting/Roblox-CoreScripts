local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent
local Rodux = require(parent2.Rodux)
local llama = require(parent2.llama)

local roduxFriendsTypes = require(parent.roduxFriendsTypes)

local actions = parent.Actions
local FriendRequestCreated = require(actions.FriendRequestCreated)

local v = {}

return function(p)
	local friendsNetworking = p.friendsNetworking

	return Rodux.createReducer(v, {
		[friendsNetworking.GetFriendRequests.Succeeded.name] = function(p, p2)
			local responseBody = p2.responseBody
			local data = responseBody.data

			local contactNamesById = {}
			for _, v in pairs(data) do
				contactNamesById[tostring(v.id)] = v.friendRequest.contactName
			end

			return llama.Dictionary.join(p, contactNamesById)
		end,
		[FriendRequestCreated.name] = function(p, p2)
			local requesteeId = tostring(p2.requesteeId)
			local contactName = p2.contactName

			return llama.Dictionary.join(p, { [requesteeId] = contactName })
		end,
	})
end