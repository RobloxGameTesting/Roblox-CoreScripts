local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Url = require(parent.Http).Url

local TrustedConnections = DataHydration.TrustedConnections
local myHttpRequest = require(TrustedConnections.Networking.myHttpRequest)

return function(p)
	local text = string.format("%s/my/trusted-friends/%s/status", Url.FRIEND_URL, tostring(p))
	return myHttpRequest(text, "GET"):andThen(function(p)
		return p and p.responseBody and p.responseBody.status
	end)
end