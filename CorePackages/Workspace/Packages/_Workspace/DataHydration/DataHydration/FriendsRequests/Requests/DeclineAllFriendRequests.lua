local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local Http = require(parent.Http)

local FriendsRequestsStoreTypes = require(script.Parent.Parent.FriendsRequestsStoreTypes)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

return function()
	local fetched = fetch({
		method = "POST",
		url = `{Http.Url.FRIEND_URL}/user/friend-requests/decline-all`,
		body = {},
		analyticsKey = "friends.decline-all-friend-requests",
		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end