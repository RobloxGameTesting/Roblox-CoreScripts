local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpRequest = require(parent.HttpRequest)
local HttpService = game:GetService("HttpService")
local BadgesUrlBuilder = require(script.Parent.BadgesUrlBuilder)

local function requestRemoveBadge(p: string)
	local badgeRemoveUrl = BadgesUrlBuilder.buildBadgeRemoveUrl(p)

	local config = HttpRequest.config({
		requestFunction = function(p: string, p2: string, p3)
			return HttpRequest.requestFunctions.RequestInternal(p, p2, p3)
		end,
	})

	return config(badgeRemoveUrl, "DELETE", { postBody = HttpService:JSONEncode({}) })
end

return requestRemoveBadge