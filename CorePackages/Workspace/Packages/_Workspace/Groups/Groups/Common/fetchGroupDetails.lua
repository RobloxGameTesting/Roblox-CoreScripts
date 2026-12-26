local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local HttpService = game:GetService("HttpService")

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local FFlagAddCommunityDeactivatedToJoinPrompt = require(parent.SharedFlags).FFlagAddCommunityDeactivatedToJoinPrompt

return function(callback, profileId: number)
	local urlBuilder = UrlBuilder.fromString("apis:profile-platform-api/v1/profiles/get")

	local components = {
		{ component = "CommunityProfileHeader" },
		{ component = "Actions" },
		{ component = "CommunityLocked" },
	}
	if FFlagAddCommunityDeactivatedToJoinPrompt then
		table.insert(components, { component = "CommunityDeactivated" })
	end
	local value = {
		profileId = profileId,
		profileType = "Community",
		components = components,
	}

	local postBody = HttpService:JSONEncode(value)

	return callback(urlBuilder(), "POST", { postBody = postBody }):andThen(function(p)
		return p.responseBody
	end)
end