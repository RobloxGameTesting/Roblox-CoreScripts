local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Url = require(parent.Http).Url

local TrustedConnections = DataHydration.TrustedConnections
local myHttpRequest = require(TrustedConnections.Networking.myHttpRequest)

return function(p)
	local text = string.format(
		"%s/users/%s/friends/find?&findFriendsType=FindTrustedFriends",
		Url.FRIEND_URL,
		tostring(p)
	)
	return myHttpRequest(text, "GET"):andThen(function(p)
		return p and p.responseBody
	end)
end