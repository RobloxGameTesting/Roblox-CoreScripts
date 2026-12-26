local RoduxFriends = script:FindFirstAncestor("RoduxFriends")
local parent = RoduxFriends.Parent
local llama = require(parent.llama)
local removeUser = require(script.Parent.removeUser)

return function(dict, p)
	local currentUserId = tostring(p.additionalData.currentUserId)
	local users = tostring(p.namedIds.users)

	local joined = llama.Dictionary.join(dict, {
		[currentUserId] = removeUser(dict[currentUserId], users),
		[users] = removeUser(dict[users], currentUserId),
	})

	joined[users] = nil

	return joined
end