local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent
local Rodux = require(parent2.Rodux)
local llama = require(parent2.llama)

local roduxFriendsTypes = require(parent.roduxFriendsTypes)

local v = {}

return function(p)
	local friendsNetworking = p.friendsNetworking

	return Rodux.createReducer(v, {
		[friendsNetworking.GetFriendsFromUserId.Succeeded.name] = function(p, data)
			if not data.queryArgs or not data.queryArgs.userSort then
				return p
			end

			local users = tostring(data.namedIds.users)
			local data2 = data.responseBody.data or {}

			local mapped = llama.Dictionary.map(data2, function(p, index)
				return index, tostring(p.id)
			end)

			return llama.Dictionary.join(p, { [users] = mapped })
		end,
	})
end