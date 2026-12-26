local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local Http = require(parent.Http)

local FollowingStoreTypes = require(script.Parent.Parent.FollowingStoreTypes)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

return function(p, network)
	local fetched = fetch({
		method = "POST",
		url = `{Http.Url.FRIEND_URL}/users/{p}/unfollow`,
		body = {},
		network = network,
		analyticsKey = "friends.unfollow-user",
		legacy = true,

		decode = function()
			return nil
		end,
	})
	return asPromise(fetched)
end