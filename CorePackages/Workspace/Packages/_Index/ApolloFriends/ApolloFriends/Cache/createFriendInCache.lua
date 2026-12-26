local ApolloFriends = script:FindFirstAncestor("ApolloFriends")
local parent = ApolloFriends.Parent

local ApolloClient = require(parent.ApolloClient)
local gql = ApolloClient.gql

local function createFriendInCache(p, data)
	local friendInCache = p.cache:writeFragment({
		data = {
			__typename = "Friend",
			id = data.userId,
			targetUserId = data.targetUserId,
			hasVerifiedBadge = data.hasVerifiedBadge or false,
			displayName = "",
		},
		fragment = gql([[
			fragment NewFriend on Friend {
				id
				targetUserId
				hasVerifiedBadge
				displayName
			}
		]]),
	})

	return friendInCache
end

return createFriendInCache