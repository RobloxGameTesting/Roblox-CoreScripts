local parent = script:FindFirstAncestor("ApolloLocalState").Parent

local ApolloClient = require(parent.ApolloClient)
local gql = ApolloClient.gql

local gql2 = gql(require(script.Parent.schema.UserProfilesCombinedNameUsernameAndIsVerifiedByUserIds))

return gql2