local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Url = require(parent.Http).Url

local TrustedConnections = DataHydration.TrustedConnections
local myHttpRequest = require(TrustedConnections.Networking.myHttpRequest)

return function(p, _: string?)
	local text = string.format("%s/users/%s/create-trusted-friend-link", Url.FRIEND_URL, tostring(p))

	return myHttpRequest(text, "POST", { postBody = {} })
end