local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local HttpService = game:GetService("HttpService")

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

return function(callback, profileId: number)
	local urlBuilder = UrlBuilder.fromString("apis:profile-platform-api/v1/profiles/get")

	local value = {
		profileId = profileId,
		profileType = "Community",
		components = {
			{ component = "Actions" },
		},
	}

	local postBody = HttpService:JSONEncode(value)

	return callback(urlBuilder(), "POST", { postBody = postBody }):andThen(function(p)
		return p.responseBody
	end)
end