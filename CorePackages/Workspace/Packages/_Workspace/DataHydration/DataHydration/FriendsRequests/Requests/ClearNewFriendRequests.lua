local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local Http = require(parent.Http)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

return function()
	local fetched = fetch({
		method = "DELETE",
		url = `{Http.Url.FRIEND_URL}/my/new-friend-requests`,
		analyticsKey = "friends.clear-new-friend-requests",
		decode = function(_)
			return nil
		end,
	})
	return asPromise(fetched)
end