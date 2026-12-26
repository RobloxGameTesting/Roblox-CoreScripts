local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local Http = require(parent.Http)

local FriendsRequestsStoreTypes = require(script.Parent.Parent.FriendsRequestsStoreTypes)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

return function()
	local fetched = fetch({
		method = "GET",
		url = `{Http.Url.FRIEND_URL}/my/new-friend-requests/count`,
		analyticsKey = "friends.get-new-friend-requests-count",
		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end