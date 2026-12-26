local FriendsMenu = script:FindFirstAncestor("FriendsMenu")
local parent = FriendsMenu.Parent

local Url = require(parent.Http).Url

return function(callback, p: string, query: string, limit: number?, cursor: string?)
	local queryString = Url:makeQueryString({
		query = query,
		cursor = cursor,
		limit = limit,
	})

	local text = string.format("%s/users/%s/friends/search?%s", Url.FRIEND_URL, p, queryString)
	return callback(text, "GET")
end