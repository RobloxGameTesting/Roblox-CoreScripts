local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local Http = require(parent.Http)
local UrlBuilder = require(parent.UrlBuilder)

local FriendsRequestsStoreTypes = require(script.Parent.Parent.FriendsRequestsStoreTypes)

local FFlagAddFriendsSessionId = require(parent.SharedFlags).FFlagAddFriendsSessionId
local FFlagFriendsRequestsRemoveRedundantParams = require(DataHydration.Flags.FFlagFriendsRequestsRemoveRedundantParams)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

return function(cursor: string?, limit: number?, p: string?)
	local url = UrlBuilder.UrlBuilder.addQueryString(`{Http.Url.FRIEND_URL}/my/friends/requests`, {
		sortOrder = if FFlagFriendsRequestsRemoveRedundantParams then nil else "Desc",
		fetchMutualFriends = if FFlagFriendsRequestsRemoveRedundantParams then nil else "true",
		limit = limit,
		cursor = cursor,
		uprankUnseen = "true",
		sessionId = if FFlagAddFriendsSessionId then p else nil,
	})

	local fetched = fetch({
		method = "GET",
		url = url,
		analyticsKey = "friends.get-friend-requests",
		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end