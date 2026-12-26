local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Http = require(parent.Http)

local RoduxNetworking = require(script.Parent.RoduxNetworking)

local text = Http.Url.APIS_URL .. "profile-platform-api/v1/profiles/get"

return function(profileId: string, p)
	return (p or RoduxNetworking.getNetworkImpl())(text, "POST", {
		postBody = {
			profileType = "User",
			profileId = profileId,
			components = {
				{ component = "Actions" },
			},
			includeComponentOrdering = false,
		},
	}):andThen(function(p)
		local contextual = p
			and p.responseBody
			and p.responseBody.components
			and p.responseBody.components.Actions
			and p.responseBody.components.Actions.contextual

		return contextual or {}
	end)
end