local RoduxFriends = script:FindFirstAncestor("RoduxFriends")
local parent = RoduxFriends.Parent
local Rodux = require(parent.Rodux)
local parent2 = script.Parent.Parent.Parent.Parent

local getDeepValue = require(parent2.getDeepValue)
local llama = require(parent.llama)

local v = {}

return function(p)
	local friendsNetworking = p.friendsNetworking

	return Rodux.createReducer(v, {
		[friendsNetworking.GetFriendRequests.Succeeded.name] = function(_, p)
			local data = p.responseBody.data
			local mapped = llama.Dictionary.map(data, function(p)
				local deepValue = getDeepValue(p, "friendRequest.originSourceType")
				return deepValue, tostring(p.id)
			end)
			return mapped
		end,
	})
end