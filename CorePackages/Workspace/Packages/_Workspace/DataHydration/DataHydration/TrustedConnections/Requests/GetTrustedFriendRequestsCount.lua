local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Url = require(parent.Http).Url

local TrustedConnections = DataHydration.TrustedConnections
local myHttpRequest = require(TrustedConnections.Networking.myHttpRequest)

return function()
	local text = string.format("%s/user/trusted-friend-requests/count", Url.FRIEND_URL)

	return myHttpRequest(text, "GET"):andThen(function(p)
		return p and p.responseBody
	end)
end