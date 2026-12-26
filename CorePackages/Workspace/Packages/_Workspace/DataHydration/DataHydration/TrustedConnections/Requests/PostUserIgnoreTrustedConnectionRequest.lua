local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Url = require(parent.Http).Url

local TrustedConnections = DataHydration.TrustedConnections
local myHttpRequest = require(TrustedConnections.Networking.myHttpRequest)

return function(p)
	local text = string.format("%s/users/%s/ignore-trusted-friend-request", Url.FRIEND_URL, tostring(p))
	return myHttpRequest(text, "POST", { postBody = {} })
end