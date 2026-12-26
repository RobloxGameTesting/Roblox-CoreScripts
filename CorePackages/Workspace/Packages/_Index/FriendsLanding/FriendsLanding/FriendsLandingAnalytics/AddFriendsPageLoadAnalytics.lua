local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local dependencies = require(FriendsLanding.dependencies)
local llama = dependencies.llama

return function(p)
	local texts = {}
	local sourceUniverseIds = {}
	local senderIds = {}
	local keys = {}
	for key, v in pairs(p.responseBody.data) do
		table.insert(
			texts,
			table.concat(
				llama.List.map(v.mutualFriendsList, function(mutualFriend)
					return mutualFriend
				end),
				","
			)
		)

		table.insert(
			sourceUniverseIds,
			if v.friendRequest.sourceUniverseId then v.friendRequest.sourceUniverseId else 0
		)

		table.insert(senderIds, v.friendRequest.senderId)
		table.insert(keys, key)
	end

	return {
		page = "friendRequests",
		requestingUserId = table.concat(senderIds, ","),
		gamesContext = table.concat(sourceUniverseIds, ","),
		absPosition = table.concat(keys, ","),
		mutualFriendsContext = table.concat(texts, ";"),
	}
end