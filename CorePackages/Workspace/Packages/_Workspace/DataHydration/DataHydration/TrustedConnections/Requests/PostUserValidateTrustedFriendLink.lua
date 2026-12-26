local HttpService = game:GetService("HttpService")

local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Url = require(parent.Http).Url

local TrustedConnections = DataHydration.TrustedConnections
local myHttpRequest = require(TrustedConnections.Networking.myHttpRequest)

return function(p, tokens)
	local text = string.format("%s/users/%s/validate-trusted-friend-link", Url.FRIEND_URL, tostring(p))

	return myHttpRequest(text, "POST", { postBody = HttpService:JSONEncode({ Tokens = tokens }) })
end