local DataHydration = script:FindFirstAncestor("DataHydration")
local Profile = DataHydration.Profile
local parent = DataHydration.Parent

local Http = require(parent.Http)
local Url = Http.Url
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local myHttpRequest = require(Profile.Networking.myHttpRequest)

local FFlagJoinabilityCTARefactor = require(parent.SharedFlags).FFlagJoinabilityCTARefactor
local FFlagUserListActionsV2 = require(parent.SharedFlags).FFlagUserListActionsV2

local result = UrlBuilder.new({
	base = Url.APIS_URL,
	path = "profile-platform-api/v1/profiles/batch/get",
})()

local list = {
	{
		component = "Actions",
		excludeContextualActions = true,
	},
}

return function(profileIds, components)
	local postBody

	if FFlagJoinabilityCTARefactor then
		postBody = {
			profileType = "User",
			profileIds = profileIds,
			components = components or list,
		}
	else
		postBody = {
			profileType = "User",
			profileIds = profileIds,
			components = {
				{ component = "Actions" },
			},
			excludeContextualActions = true,
		}

		if FFlagUserListActionsV2 and components then
			postBody.components = components
		end
	end
	return myHttpRequest(result, "POST", { postBody = postBody }):catch(function(message)
		error(message)
	end)
end