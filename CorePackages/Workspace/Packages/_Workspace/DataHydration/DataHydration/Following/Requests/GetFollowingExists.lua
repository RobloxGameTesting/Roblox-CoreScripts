local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local Http = require(parent.Http)

local FollowingStoreTypes = require(script.Parent.Parent.FollowingStoreTypes)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

return function(targetUserIds)
	local fetched = fetch({
		method = "POST",
		url = `{Http.Url.FRIEND_URL}/user/following-exists`,
		body = { targetUserIds = targetUserIds },
		analyticsKey = "friends.get-following-exists",
		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end