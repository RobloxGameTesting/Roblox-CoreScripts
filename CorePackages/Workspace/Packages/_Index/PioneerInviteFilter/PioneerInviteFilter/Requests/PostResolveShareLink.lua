local HttpService = game:GetService("HttpService")
local PioneerInviteFilter = script:FindFirstAncestor("PioneerInviteFilter")
local parent = PioneerInviteFilter.Parent

local Url = require(parent.Http).Url

return function(callback, linkId: string, linkType: string)
	local postBody = HttpService:JSONEncode({
		linkId = linkId,
		linkType = linkType,
	})

	local text = string.format("%ssharelinks/v1/resolve-link", Url.APIS_URL)
	return callback(text, "POST", { postBody = postBody })
end