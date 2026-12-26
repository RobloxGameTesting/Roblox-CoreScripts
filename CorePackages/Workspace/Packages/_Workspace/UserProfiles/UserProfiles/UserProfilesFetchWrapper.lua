local UserProfiles = script:FindFirstAncestor("UserProfiles")
local parent = UserProfiles.Parent

local ApolloClient = require(parent.ApolloClient)
local React = require(parent.React)

local useUserProfilesFetch = require(script.Parent.Hooks).useUserProfilesFetch

local function UserProfilesFetchWrapper(params)
	local userProfilesFetch = useUserProfilesFetch({
		userIds = params.userIds,
		query = params.query,
	})

	return params.renderComponent(userProfilesFetch)
end

return UserProfilesFetchWrapper