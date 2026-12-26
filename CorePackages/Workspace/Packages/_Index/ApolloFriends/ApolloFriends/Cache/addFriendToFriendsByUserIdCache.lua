local ApolloFriends = script:FindFirstAncestor("ApolloFriends")
local parent = ApolloFriends.Parent

local Cryo = require(parent.Cryo)
local ApolloLocalState = require(parent.ApolloLocalState)
local utils = ApolloLocalState.typePolicies.utils

local createFriendInCache = require(script.Parent.createFriendInCache)

local function addFriendToFriendsByUserIdCache(p, data)
	local friendInCache = createFriendInCache(p, {
		userId = data.userId,
		targetUserId = data.targetUserId,
		hasVerifiedBadge = data.hasVerifiedBadge,
	})

	p.cache:modify({
		id = p.cache:identify({ __typename = "AllFriendsPage" }),
		fields = {
			allFriendsByUserId = function(_, userId, _)
				if userId.targetUserId == data.targetUserId then
					return (Cryo.Dictionary.join(userId, {
						friends = utils.mergeListsWithoutDuplicates(userId.friends, { friendInCache }, "__ref"),
					}))
				end
				return userId
			end,
		},
	})
end

return addFriendToFriendsByUserIdCache