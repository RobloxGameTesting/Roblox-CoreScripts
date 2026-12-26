local HttpService = game:GetService("HttpService")
local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Url = require(parent.Http).Url

local TrustedConnections = DataHydration.TrustedConnections
local myHttpRequest = require(TrustedConnections.Networking.myHttpRequest)

return function(p: string?, p2: number?)
	local texts = {}
	if p ~= nil then
		table.insert(texts, string.format("cursor=%s", HttpService:UrlEncode(p)))
	end
	if p2 ~= nil then
		table.insert(texts, string.format("limit=%d", p2))
	end

	local text = string.format("%s/my/trusted-friends/candidates", Url.FRIEND_URL)
	if #texts > 0 then
		text = string.format("%s?%s", text, table.concat(texts, "&"))
	end

	return myHttpRequest(text, "GET"):andThen(function(p)
		return p and p.responseBody
	end)
end