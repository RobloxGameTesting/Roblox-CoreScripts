local RoduxFriends = script:FindFirstAncestor("RoduxFriends")
local parent = RoduxFriends.Parent
local Rodux = require(parent.Rodux)

local v = {}

return function(p)
	local friendsNetworking = p.friendsNetworking

	return Rodux.createReducer(v, {
		[friendsNetworking.GetFriendRequests.Succeeded.name] = function(options, p)
			local options2 = options or {}
			local count = options2.count or 0
			local requestsById = options2.requestsById or {}

			local data = p.responseBody.data
			local nextPageCursor = p.responseBody.nextPageCursor

			if nextPageCursor == options2.lastCursor and nextPageCursor ~= nil then
				return options2
			end

			for i, v in ipairs(data) do
				local request = count + i
				if not requestsById[tostring(v.id)] then
					requestsById[tostring(v.id)] = request
				end
			end

			return {
				count = count + #data,

				lastCursor = nextPageCursor,
				requestsById = requestsById,
			}
		end,
	})
end