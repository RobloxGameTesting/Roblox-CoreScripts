local ApolloLocalState = script:FindFirstAncestor("ApolloLocalState")
local parent = ApolloLocalState.Parent

local ApolloClient = require(parent.ApolloClient)
local gql = ApolloClient.gql

local gql2 = gql(require(script.Parent.schema.UserProfilesAllNamesByUserIdsNew))

local gql3 = gql(require(script.Parent.schema.UserProfilesAllNamesByUserIds))

if game:GetEngineFeature("PlatformFriendsService") and game:GetEngineFeature("PlatformFriendsProfile") then
	return gql2
end
return gql3