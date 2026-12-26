local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local Http = require(parent.Http)
local UrlBuilder = require(parent.UrlBuilder)

local FriendsRecommendationsStoreTypes = require(script.Parent.Parent.FriendsRecommendationsStoreTypes)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

return function(p: string, source: string?)
	local url = UrlBuilder.UrlBuilder.addQueryString(
		`{Http.Url.FRIEND_URL}/users/{p}/friends/recommendations`,
		{ source = source }
	)

	local fetched = fetch({
		method = "GET",
		url = url,
		analyticsKey = "friends.get-friend-recommendations",
		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end