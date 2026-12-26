local HttpService = game:GetService("HttpService")
local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Url = require(parent.Http).Url

local TrustedConnections = DataHydration.TrustedConnections
local myHttpRequest = require(TrustedConnections.Networking.myHttpRequest)
local getLocalPlayerUserId = require(DataHydration.DataHydrationUtils).getLocalPlayerUserId

return function(list)
	local localPlayerUserId = getLocalPlayerUserId()
	local urlEncode = HttpService:UrlEncode(table.concat(list, ","))

	local text = string.format(
		"%s/user/%s/multiget-are-trusted-friends?userids=%s",
		Url.FRIEND_URL,
		tostring(localPlayerUserId),
		urlEncode
	)

	return myHttpRequest(text, "GET"):andThen(function(p)
		return p and p.responseBody and p.responseBody.trustedFriendsId
	end)
end