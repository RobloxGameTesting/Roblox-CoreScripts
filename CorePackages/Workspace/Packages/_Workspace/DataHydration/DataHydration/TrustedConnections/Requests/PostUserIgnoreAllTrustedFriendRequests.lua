local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Url = require(parent.Http).Url

local TrustedConnections = DataHydration.TrustedConnections
local myHttpRequest = require(TrustedConnections.Networking.myHttpRequest)

return function()
	local text = string.format("%s/user/trusted-friend-requests/ignore-all", Url.FRIEND_URL)
	return myHttpRequest(text, "POST", { postBody = {} })
end